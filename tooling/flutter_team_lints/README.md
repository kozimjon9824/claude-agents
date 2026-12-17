# flutter_team_lints

Analyzer plugin with the team's rules, so the IDE and `flutter analyze` flag them while you type — no agent needed.

| Rule | Kind | What it catches |
|---|---|---|
| `avoid_emit_after_await_without_is_closed` | warning (on by default) | `emit()` in a Cubit after an `await` with no `if (isClosed) return;` in between — crashes when the user leaves the screen early |
| `dispose_owned_resources` | warning (on by default) | `TextEditingController`, `FocusNode`, other `ChangeNotifier`s, `AnimationController`, `StreamSubscription`, `Timer`, `StreamController` fields of a `State` or Cubit/Bloc never released in `dispose()`/`close()` |
| `avoid_secrets_in_shared_preferences` | warning (on by default) | `SharedPreferences.setString('access_token', …)` and similar keys (token, pin, password, otp, session, cvv, card number…) |
| `avoid_hardcoded_ui_strings` | lint (opt-in) | Letters in string literals passed to `Text`, `SelectableText`, `TextSpan(text:)`, `Tooltip(message:)`, `Semantics(label:/hint:)`, `InputDecoration(hintText:/labelText:/…)`. `'key'.tr()` is fine |
| `avoid_hardcoded_colors` | lint (opt-in) | `Color(0x…)`, `Color.fromARGB(…)`, `Colors.red` (except `Colors.transparent`) outside files whose path contains theme/color/palette/design_system/tokens |
| `ui_file_too_long` | lint (opt-in) | UI files (under `presentation/` or named `*_page/_screen/_view/_widget/_sheet/_dialog.dart`) over 250 lines |

Generated files (`*.g.dart`, `*.freezed.dart`, …) and code outside `lib/` are skipped.

## Requirements
Dart 3.10 / Flutter 3.38 or newer (analyzer plugins). Check with `flutter --version`.

## Use it in a project
In the project's `analysis_options.yaml` (top level, not in an included file):

```yaml
plugins:
  flutter_team_lints:
    git:
      url: https://github.com/kozimjon9824/claude-agents.git
      path: tooling/flutter_team_lints
      ref: main            # pin a commit SHA for stable CI
    # or, while developing the rules locally:
    # path: /Users/<you>/claude-agents/tooling/flutter_team_lints
    diagnostics:
      avoid_hardcoded_ui_strings: true
      avoid_hardcoded_colors: true
      ui_file_too_long: true
```

Then restart the Dart analysis server in the IDE (VS Code: *Dart: Restart Analysis Server*) and run `flutter analyze`.

Silence one place with `// ignore: flutter_team_lints/avoid_hardcoded_colors` (always add why), a whole file with `// ignore_for_file: flutter_team_lints/<rule>`, or turn a rule off with `<rule>: false` under `diagnostics`.

## Develop and test the rules
```bash
cd tooling/flutter_team_lints
dart pub get
dart test
```
`pubspec.yaml` uses `any` for the analyzer packages so the first `pub get` picks versions that fit your SDK; once the tests pass, pin them from `pubspec.lock`. The tests use small stand-ins for Flutter types (`test/stubs.dart`) because the rules match classes by name.

## Limits
- Name-based matching: a class of yours named `Text` or `State` is treated like Flutter's.
- `avoid_emit_after_await_without_is_closed` looks at code order, not control flow: an `isClosed` check in another branch counts, and an await in an earlier branch counts too. Use `// ignore:` with a reason for the rare false positive.
- `dispose_owned_resources` skips fields set from a constructor parameter (owned by someone else) and looks for `name.dispose()/cancel()/close()` anywhere in the class.
