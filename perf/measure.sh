#!/usr/bin/env bash
# Repeatable performance measurements for a Flutter app. Run from the app's root.
# Every command prints a short human summary and appends one JSON line to
# .claude/perf/measurements.jsonl, so before/after runs can be compared with `compare`.
#
#   measure.sh size    [android|ios] [extra flutter build args…]   release build size + top contributors
#   measure.sh startup [extra flutter run args…]                   time to first frame, profile mode
#   measure.sh memory  <android-package> [samples] [interval-sec]  Android PSS over time (adb)
#   measure.sh storage <android-package | ios-bundle-id>           app data on the device/simulator
#   measure.sh assets                                              largest files under assets/
#   measure.sh compare [label-before] [label-after]                last two runs (or by label) per metric
#
# Set PERF_LABEL to tag a run (e.g. PERF_LABEL=before). Uses $CLAUDE_FLUTTER (e.g. "fvm flutter") if set.
set -uo pipefail

OUT_DIR=".claude/perf"; OUT="$OUT_DIR/measurements.jsonl"; mkdir -p "$OUT_DIR"
LABEL="${PERF_LABEL:-}"
read -r -a FLUTTER <<<"${CLAUDE_FLUTTER:-flutter}"
die()  { echo "measure: $*" >&2; exit 1; }
need() { command -v "$1" >/dev/null || die "missing tool: $1"; }
record() { # metric, json-object
  jq -nc --arg m "$1" --arg l "$LABEL" --arg t "$(date -u +%FT%TZ)" \
     --arg c "$(git rev-parse --short HEAD 2>/dev/null || echo -)" --argjson v "$2" \
     '{time:$t, commit:$c, label:$l, metric:$m} + $v' >> "$OUT"
}
kb() { awk -v b="$1" 'BEGIN { printf "%.1f MB", b/1048576 }'; }
need jq

cmd="${1:-}"; shift || true
case "$cmd" in

size)
  PLATFORM="${1:-android}"; shift || true
  case "$PLATFORM" in
    android) BUILD=(build apk --release --analyze-size --target-platform android-arm64) ;;
    ios)     BUILD=(build ipa --release --analyze-size --no-codesign) ;;
    *) die "platform must be android or ios" ;;
  esac
  LOG="$OUT_DIR/size-$PLATFORM.log"
  echo "Building ($PLATFORM, release, arm64)… this takes a few minutes"
  "${FLUTTER[@]}" "${BUILD[@]}" "$@" >"$LOG" 2>&1 || die "build failed — see $LOG"
  JSON=$(grep -Eo '[^ ]*code-size-analysis_[0-9]+\.json' "$LOG" | tail -1)
  JSON="${JSON/#\~/$HOME}"
  [ -f "$JSON" ] || die "size analysis file not found — see $LOG"
  cp "$JSON" "$OUT_DIR/size-$PLATFORM-latest.json"
  TOTAL=$(jq '.precompressed_size // .value // 0' "$JSON")
  [ "$TOTAL" = 0 ] && TOTAL=$(jq '[.children[]?.value] | add // 0' "$JSON")
  echo "Total ($PLATFORM arm64, uncompressed contents): $(kb "$TOTAL")"
  echo "Top-level breakdown:"
  jq -r '.children[]? | "\(.value)\t\(.n)"' "$JSON" | sort -rn | head -8 | while IFS=$'\t' read -r v n; do printf "  %-40s %s\n" "$n" "$(kb "$v")"; done
  echo "Largest Dart packages:"
  jq -r '.. | objects | select(.n? == "package:" or (.n? // "" | startswith("package:"))) | "\(.value // 0)\t\(.n)"' "$JSON" 2>/dev/null \
    | sort -rn | awk '!seen[$2]++' | head -10 | while IFS=$'\t' read -r v n; do printf "  %-40s %s\n" "$n" "$(kb "$v")"; done
  ARTIFACT=$(grep -Eo '(build/[^ ]+\.(apk|ipa))' "$LOG" | tail -1)
  ART_BYTES=0; [ -n "$ARTIFACT" ] && [ -f "$ARTIFACT" ] && ART_BYTES=$(wc -c <"$ARTIFACT" | tr -d ' ')
  [ "$ART_BYTES" -gt 0 ] && echo "Artifact on disk ($ARTIFACT): $(kb "$ART_BYTES")  (download size from the stores is smaller)"
  record "size_$PLATFORM" "$(jq -nc --argjson t "$TOTAL" --argjson a "$ART_BYTES" '{bytes:$t, artifact_bytes:$a}')"
  ;;

startup)
  echo "Running in profile mode with --trace-startup (needs a device; the app exits after the first frame)…"
  rm -f build/start_up_info.json
  "${FLUTTER[@]}" run --profile --trace-startup "$@" >"$OUT_DIR/startup.log" 2>&1 || true
  [ -f build/start_up_info.json ] || die "no build/start_up_info.json — see $OUT_DIR/startup.log"
  J=build/start_up_info.json
  FW=$(jq '(.timeToFrameworkInitMicros // 0)/1000 | floor' $J)
  FF=$(jq '(.timeToFirstFrameMicros // 0)/1000 | floor' $J)
  FR=$(jq '(.timeToFirstFrameRasterizedMicros // 0)/1000 | floor' $J)
  echo "Framework init: ${FW} ms · first frame built: ${FF} ms · first frame rasterized: ${FR} ms"
  record startup "$(jq -nc --argjson a "$FW" --argjson b "$FF" --argjson c "$FR" '{framework_init_ms:$a, first_frame_ms:$b, first_frame_rasterized_ms:$c}')"
  ;;

memory)
  need adb; PKG="${1:?android package name}"; N="${2:-10}"; INT="${3:-3}"
  adb shell pidof "$PKG" >/dev/null 2>&1 || die "$PKG is not running — start it in profile or release mode first"
  echo "Sampling PSS of $PKG: $N samples every ${INT}s. Repeat the flow you want to check (open/close a screen) meanwhile."
  SAMPLES=()
  for ((i=1; i<=N; i++)); do
    P=$(adb shell dumpsys meminfo "$PKG" | tr -d '\r' | grep -E '^[[:space:]]*TOTAL( PSS)?:?[[:space:]]+[0-9]+' | head -1 | grep -Eo '[0-9]+' | head -1)
    [ -n "$P" ] || die "could not read meminfo"
    SAMPLES+=("$P"); printf "  #%-3s %s\n" "$i" "$(kb $((P*1024)))"
    [ "$i" -lt "$N" ] && sleep "$INT"
  done
  ARR=$(printf '%s\n' "${SAMPLES[@]}" | jq -sc .)
  FIRST=${SAMPLES[0]}; LAST=${SAMPLES[$((N-1))]}; MAX=$(printf '%s\n' "${SAMPLES[@]}" | sort -n | tail -1)
  echo "First $(kb $((FIRST*1024))) · last $(kb $((LAST*1024))) · peak $(kb $((MAX*1024))) · growth $(kb $(((LAST-FIRST)*1024)))"
  echo "Note: steady growth across repeated identical flows suggests a leak; one-off growth after the first visit is usually caches."
  record memory_android "$(jq -nc --arg p "$PKG" --argjson s "$ARR" '{package:$p, pss_kb:$s, first_kb:$s[0], last_kb:$s[-1], peak_kb:($s|max)}')"
  ;;

storage)
  ID="${1:?android package or ios bundle id}"
  if command -v adb >/dev/null && adb shell pm path "$ID" >/dev/null 2>&1; then
    echo "Android app data for $ID (run-as works for debuggable/profile builds):"
    adb shell run-as "$ID" du -sk . files cache databases shared_prefs app_flutter 2>/dev/null | tr -d '\r' \
      | while read -r k d; do printf "  %-16s %s\n" "$d" "$(kb $((k*1024)))"; done
    TOTAL=$(adb shell run-as "$ID" du -sk . 2>/dev/null | tr -d '\r' | awk '{print $1}')
  elif command -v xcrun >/dev/null && DIR=$(xcrun simctl get_app_container booted "$ID" data 2>/dev/null); then
    echo "iOS simulator data container for $ID:"
    for d in Documents Library/Caches Library/Application\ Support tmp; do
      [ -d "$DIR/$d" ] && printf "  %-22s %s\n" "$d" "$(kb $(( $(du -sk "$DIR/$d" | awk '{print $1}')*1024 )))"
    done
    TOTAL=$(du -sk "$DIR" | awk '{print $1}')
  else
    die "no connected Android device with $ID and no booted iOS simulator with it"
  fi
  [ -n "${TOTAL:-}" ] && echo "Total: $(kb $((TOTAL*1024)))" && record storage "$(jq -nc --arg id "$ID" --argjson k "$TOTAL" '{app:$id, total_kb:$k}')"
  ;;

assets)
  [ -d assets ] || die "no assets/ directory"
  echo "Largest files under assets/:"
  find assets -type f -exec wc -c {} + 2>/dev/null | grep -v ' total$' | sort -rn | head -15 \
    | while read -r b f; do printf "  %-60s %s\n" "$f" "$(kb "$b")"; done
  TOTAL=$(find assets -type f -exec wc -c {} + 2>/dev/null | grep -v ' total$' | awk '{s+=$1} END {print s+0}')
  echo "Total assets: $(kb "$TOTAL")"
  record assets "$(jq -nc --argjson b "$TOTAL" '{bytes:$b}')"
  ;;

compare)
  [ -f "$OUT" ] || die "no measurements yet"
  A="${1:-}"; B="${2:-}"
  jq -rs --arg a "$A" --arg b "$B" '
    group_by(.metric)[] as $g
    | (if $a != "" then ($g | map(select(.label == $a)) | last) else ($g | if length > 1 then .[-2] else null end) end) as $x
    | (if $b != "" then ($g | map(select(.label == $b)) | last) else ($g | last) end) as $y
    | select($x != null and $y != null and $x != $y)
    | ($x | to_entries | map(select(.value|type=="number")) | from_entries) as $xn
    | ($y | to_entries | map(select(.value|type=="number")) | from_entries) as $yn
    | $xn | keys[] as $k | select($yn[$k] != null)
    | "\($g[0].metric).\($k): \($xn[$k]) → \($yn[$k])  (\(if $xn[$k] == 0 then "n/a" else ((($yn[$k]-$xn[$k])*1000/$xn[$k]|round)/10|tostring) + "%" end))"
  ' "$OUT"
  ;;

*) sed -n '2,13p' "$0"; exit 1 ;;
esac
