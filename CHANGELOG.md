# Changelog

## 2026-12-18
- Added `tooling/flutter_team_lints`: analyzer plugin with six team rules and tests (not yet run — see its README).
- Added `tooling/bricks/clean_feature`: mason brick for a full feature in the team's stack, with tests and DI registration.
- `flutter-code-reviewer` defers to the lint plugin when it is enabled; `feature-pipeline` starts new features from the brick when the project has it.

## 2026-12-17
- Added `README.uz.md`: Uzbek description of every agent, the skill and the tools.
- Added `flutter-performance-auditor` (measures size, startup, memory/leaks, storage; static scan; read-only) and `flutter-performance-optimizer` (one fix at a time with before/after numbers; asks before asset, package and release-build changes).
- Added `perf/measure.sh` (size, startup, memory, storage, assets, compare) and a Performance budgets section in `templates/CLAUDE.md`.

## 2026-11-23
- Added `hooks/`: `guard-bash.sh` (deny/ask before production hosts, force or protected-branch pushes, destructive SQL, Keychain reads, wide deletes), `dart-format-analyze.sh` (format + analyzer errors back to Claude after each edit), `telegram-notify.sh` (minimal Telegram notifications from the Keychain-stored bot), and `settings.example.json`.
- Added `ci/gitlab/`: advisory merge request review with `flutter-code-reviewer` in GitLab CI (headless `claude -p`, read-only tools, one updatable MR comment, secret-leak guard, fork and diff-size limits).

## 2026-11-20
- Safety: `figma-matcher`, `simulator-qa-tester` and `jira-writer` can no longer edit files (`disallowedTools`). Live API calls and database access are dev/staging only and read-only by default; data-changing steps need explicit confirmation.
- `flutter-refactorer` hands bug and security fixes back to the main session instead of skipping them silently; `feature-pipeline` now owns those fixes, has a preflight step, guidance for the implementation step and at most two review rounds.
- `flutter-test-writer` marks tests that expose app bugs as `skip: 'APP BUG: …'`; the pipeline treats them as open, not green.
- `flutter-code-reviewer`: file-size and hygiene rules are defaults the project's `CLAUDE.md` can override.
- Uzbek trigger phrases in every agent description; neutral examples instead of internal project names.
- Added `templates/CLAUDE.md`.
- Earlier today: added `mobile-security-auditor`, `dependency-upgrader`, `release-notes-writer`, `patrol-test-writer` and the `feature-pipeline` skill; extended `api-integrator`, `flutter-test-writer`, `flutter-bug-investigator`; `jira-writer` drafts before posting.
