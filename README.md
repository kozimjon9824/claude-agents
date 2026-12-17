# Claude Code agents for Flutter development

**English** · [O'zbekcha](README.uz.md)

Fifteen [Claude Code subagents](https://code.claude.com/docs/en/sub-agents) that speed up day-to-day Flutter work: wiring APIs, matching Figma, reviewing, refactoring, testing (including golden and Patrol E2E tests), debugging crashes, performance (size, startup, memory), translations, security, dependency upgrades, release notes and Jira — plus a `feature-pipeline` skill that chains them.

Each agent reads the rules of the project it runs in (`CLAUDE.md`, `.cursor/rules`), so they work in any Flutter project. Start from [`templates/CLAUDE.md`](templates/CLAUDE.md): the more of it you fill in (commands, environments, test data, code rules), the less the agents guess or ask.

Agents work against dev/staging only, never production; anything that writes data, posts to Jira or pushes code waits for your confirmation.

| Agent | What it does | Edits files? |
|---|---|---|
| `api-integrator` | Connects a backend endpoint end to end from backend source, OpenAPI or a live call: DTO, Retrofit method, repository, domain model, code generation, live check | yes |
| `figma-matcher` | Compares a Figma frame with the running screen and lists pixel differences with exact fixes | no |
| `flutter-code-reviewer` | Reviews changes against project rules: localization, state, layout, 250-line files, widgets folder, accessibility… | no |
| `flutter-refactorer` | Applies review findings without changing behaviour: splits pages into widgets, `const`, keys, tokens | yes |
| `flutter-test-writer` | Writes and runs cubit, repository, widget and golden tests | tests only |
| `flutter-bug-investigator` | Finds a bug's root cause from logs, data or a crash report (symbolicates obfuscated traces), reports the smallest fix and a reproducing test | no |
| `l10n-auditor` | Missing/unused/undefined translation keys, hard-coded strings, Cyrillic script checks | no |
| `simulator-qa-tester` | Runs user flows on the iOS Simulator and checks the screen against backend data | no |
| `patrol-test-writer` | Writes and runs Patrol E2E tests for critical flows on dev/staging, adds stable widget keys, checks for flakiness | tests + keys |
| `flutter-performance-auditor` | Measures release size, startup, RAM and leaks, on-device storage; scans for costly patterns (oversized decoded images, undisposed controllers, rebuilds, main-isolate work, unused packages/assets); prioritized fix list | no |
| `flutter-performance-optimizer` | Applies performance fixes one at a time, measures before/after, keeps only what helps; asks before asset, package and release-build changes | yes |
| `jira-writer` | Writes finished work to Jira in the team's existing style and moves it to Done | Jira only |
| `mobile-security-auditor` | Security review for finance/banking apps: storage, secrets, logs, TLS/pinning, screenshots, release hardening, deep links | no |
| `dependency-upgrader` | Upgrades packages in small batches, reads changelogs, migrates code, keeps analyze and tests green | yes |
| `release-notes-writer` | Internal changelog plus uz/ru/en App Store and Google Play notes within store limits | no |

## Skill

| Skill | What it does |
|---|---|
| `feature-pipeline` | Jira ticket → API → UI → tests → review → simulator QA → MR draft, with an analyze/test gate after every step; pushes and Jira updates only after you confirm |

## Install

```bash
git clone https://github.com/kozimjon9824/claude-agents.git ~/claude-agents
```

Link the folder so Claude Code loads the agents in every project (move any existing `~/.claude/agents` aside first):

```bash
ln -s ~/claude-agents/agents ~/.claude/agents
```

Link the skills the same way (move any existing `~/.claude/skills` aside first):

```bash
ln -s ~/claude-agents/skills ~/.claude/skills
```

Open a new Claude Code session — the agents load at session start.

To install for one project only, copy the files into that project's `.claude/agents/` and `.claude/skills/` instead.

## Update

```bash
git -C ~/claude-agents pull
```

## Use

Ask in plain words, e.g.:

- "review my changes with flutter-code-reviewer", then "apply it with flutter-refactorer"
- "compare Figma frame 5351:1710 with the screen using figma-matcher"
- "write tests for the orders cubit with flutter-test-writer"
- "audit translations with l10n-auditor"
- "security review my changes with mobile-security-auditor"
- "audit performance with flutter-performance-auditor", then "apply it with flutter-performance-optimizer"
- "implement ABC-123 end to end" (uses the `feature-pipeline` skill)

Claude also picks an agent on its own when a task matches its description.

## Requirements

- Claude Code
- Flutter SDK on `PATH` (or resolvable from the project's `.dart_tool/package_config.json`)
- Optional tools some agents use: an iOS Simulator (`simulator-qa-tester`, `figma-matcher`, `patrol-test-writer`), Patrol CLI (`patrol-test-writer`), a Figma MCP connection (`figma-matcher`), a Jira MCP connection (`jira-writer`)

## Merge request review in GitLab CI

`ci/gitlab/` runs `flutter-code-reviewer` headless (`claude -p`) on every merge request and posts one advisory comment, updated on each push.

1. Copy `ci/gitlab/claude_review.sh` → `ci/claude_review.sh` and `ci/gitlab/claude-review.gitlab-ci.yml` → `ci/claude-review.gitlab-ci.yml` in your project; `include` it and add a `review` stage. Fill in `CLAUDE_CODE_VERSION` and `CLAUDE_AGENTS_REF` (or commit the agent to `.claude/agents/flutter-code-reviewer.md` — the script prefers the project's copy).
2. CI/CD variables (Settings → CI/CD → Variables), **masked**:
   - `ANTHROPIC_API_KEY` — a key with a spending limit; or, behind a company LLM gateway, `ANTHROPIC_BASE_URL` + `ANTHROPIC_AUTH_TOKEN`.
   - `GITLAB_REVIEW_TOKEN` — a project access token, role Reporter, scope `api`, short expiry. Used only to post the comment; it is removed from Claude's environment before the review runs.
   MR pipelines usually run on unprotected branches, so these can't be "protected" variables — keep both tokens low-privilege.
3. Open an MR that touches `lib/` or `test/`.

Safety: read-only tools only (`Read`, `Grep`, `Glob`, `git diff/log/show`), no web tools, diff text treated as data, skipped for forks and for diffs over `CLAUDE_REVIEW_MAX_DIFF_LINES`, the comment is never posted if it contains a secret value, and the job never fails the pipeline. The job sends the diff and the files Claude reads to the model provider — check that this is allowed for your code.

## Hooks

Deterministic checks that run whatever agent is active — the backstop for the rules written in the agents' prompts.

| Hook | Event | What it does |
|---|---|---|
| `hooks/guard-bash.sh` | `PreToolUse` (Bash, WebFetch) | **Denies** production hosts, force pushes, pushes to main/master/develop/release, `DROP`/`TRUNCATE`, Keychain reads, `rm -rf` of `/`, `~` or `..`. **Asks** before any other push, `git reset --hard`/`clean -f`/`branch -D`, and database writes |
| `hooks/dart-format-analyze.sh` | `PostToolUse` (Edit, Write, MultiEdit) | Runs `dart format` on the edited `.dart` file (generated files skipped) and sends analyzer **errors** back to Claude so it fixes them immediately |
| `hooks/telegram-notify.sh` | `SubagentStop`, `Notification` (async) | Short Telegram message when one of your agents finishes or Claude is waiting for your approval. Minimal by default — no code or findings leave your machine unless you set `TELEGRAM_NOTIFY_MODE=summary|full`; `mobile-security-auditor` is always minimal |

Setup:
1. `brew install jq`
2. Merge `hooks/settings.example.json` into `~/.claude/settings.json` (keep your existing keys), then check with `/hooks` in Claude Code. Paths assume the repo is at `~/claude-agents`.
3. Production hosts: one per line in `<project>/.claude/prod-hosts`, or comma-separated in `CLAUDE_PROD_HOSTS`. Without them the host check does nothing.
4. FVM: `export CLAUDE_DART="fvm dart"`. To format without analyzing: `CLAUDE_HOOK_ANALYZE=0`.
5. Telegram: create a bot with @BotFather, send it one message, get your chat id from `https://api.telegram.org/bot<token>/getUpdates`, then store both in the Keychain (not in env, where Claude's Bash tool could read them):
   ```bash
   security add-generic-password -s claude-telegram-bot  -a "$USER" -w '<bot token>'
   security add-generic-password -s claude-telegram-chat -a "$USER" -w '<chat id>'
   ```

The hooks never fail the session: if `jq`, `dart` or the network is missing they do nothing. Hooks are a guard rail, not a sandbox — keep production credentials off the machine you run agents on. Turn all hooks off for one run with `claude --settings '{"disableAllHooks": true}'`.

## Performance measurements

`perf/measure.sh` gives the performance agents (and you) repeatable numbers. Run it from the app root; results go to `.claude/perf/measurements.jsonl` (add `.claude/perf/` to `.gitignore`).

```bash
M=~/claude-agents/perf/measure.sh
PERF_LABEL=before $M size android          # release arm64 size + biggest parts and packages
PERF_LABEL=before $M startup --flavor dev  # time to first frame, profile mode, device needed
PERF_LABEL=before $M memory uz.example.app 10 3   # Android PSS over time while you repeat a flow
$M storage uz.example.app                  # app data on device / iOS simulator
$M assets                                  # largest asset files
# …change something…
PERF_LABEL=after  $M size android
$M compare before after
```

Needs `jq`; `adb` for Android memory/storage, Xcode for iOS. Set `CLAUDE_FLUTTER="fvm flutter"` for FVM. Numbers are only comparable on the same device, build mode and flavor.

## Tooling: lint rules and feature brick

Deterministic helpers that do part of the agents' job for free, every time:

- [`tooling/flutter_team_lints`](tooling/flutter_team_lints) — analyzer plugin (Dart 3.10 / Flutter 3.38+). Flags in the IDE and `flutter analyze`: `emit()` after `await` without `isClosed`, undisposed controllers/subscriptions/timers, secrets in SharedPreferences (on by default), and opt-in hard-coded UI text, hard-coded colors and UI files over 250 lines. `flutter-code-reviewer` relies on it when it is enabled.
- [`tooling/bricks/clean_feature`](tooling/bricks/clean_feature) — mason brick: `mason make clean_feature --name cards --entity card --path /v1/cards` generates data/domain/presentation, DI registration, l10n-ready page and bloc_test/mocktail tests in the team's stack. `feature-pipeline` uses it when the project has it.

Each folder's README has setup steps.
