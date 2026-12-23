# Contributing to C.O.L.O.R.

English | [简体中文](CONTRIBUTING_CN.md)

Thank you for your interest in improving **C.O.L.O.R.**! Because this is a local-first AI journal and personal knowledge workspace, we take extra care with changes touching local storage, privacy boundaries, database migrations, agent orchestration, and LLM provider adapters.

## Ways You Can Help

- Report reproducible bugs with platform, version, and steps to reproduce.
- Improve documentation, UI copy, or any of the 18 localization files in `lib/l10n/`.
- Fix layout, accessibility, or platform-specific issues on Android/iOS.
- Add or expand unit, widget, or integration tests.
- Add or refine LLM provider adapters, card templates, or export/import flows.
- Propose new agent skills (`SKILL.md`) or companion character tooling.

For significant product or architectural changes, please open an issue or discussion first to align on the design before sending a large pull request.

## Changes That Require Design Alignment First

Please seek feedback from maintainers before submitting large PRs affecting:

- Drift database schema, migrations, or local workspace storage layouts.
- Multi-agent orchestration, event-bus dispatch, background tasks, or skill execution.
- App lock, file permissions, backup/restore credential handling, or privacy boundaries.
- Core `llm_client` abstractions or provider authentication flows.
- Primary navigation, timeline/card models, todo/goal/mood semantics.
- Anything introducing cloud dependencies, remote telemetry, or account servers.

## Issue Labels & Workflow

Issues are commonly categorized by:

- **Type**: `type: bug`, `type: feature`, `type: enhancement`, `type: docs`, `type: question`
- **Area**: `area: timeline`, `area: todo-goals`, `area: mood`, `area: ai-agents`, `area: llm-provider`, `area: local-first`, `area: android`, `area: ios`, `area: i18n`, `area: ux`
- **Priority**:
  - `priority: p0` — Data loss, privacy exposure, startup crash, or broken core capture flow.
  - `priority: p1` — Blocked daily workflow (card generation, LLM setup, backup/restore, app lock).
  - `priority: p2` — Notable usability improvements or common platform bugs.
  - `priority: p3` — Nice-to-have ideas and long-term experiments.

Typical lifecycle: `new issue` → `triage` → `needs info` / `accepted` / `not planned` → `ready for contributor` → `in progress` → `done`.

## Pull Request Guidelines

1. Fork the repository and branch off the main development branch.
2. Keep each PR focused on a single topic; split unrelated edits.
3. Follow the existing project architecture:
   - MVVM with screen-scoped `ChangeNotifier` view models and `provider`.
   - Register repositories and services in `lib/config/dependencies.dart`.
   - Access shared data operations through `ColorRouter`.
   - Use `Result<T>` and `Command` for explicit async state and error handling.
   - Never edit generated `*.g.dart` or generated localization files manually.
4. Keep user-visible text localized in `lib/l10n/` and run `flutter gen-l10n`.
5. Attach screenshots or short recordings for UI changes, and include a clear test plan.

## Testing Expectations

Behavior changes should ship with corresponding test coverage in the same PR:

- **Unit tests**: Domain models, utilities, repositories, services, agents, database logic, and non-UI ViewModel logic.
- **Widget tests**: Screen rendering, interactions, dialogs/sheets, empty/loading/error states, and localization.
- **Integration / regression tests**: Cross-layer flows such as capture → card generation, backup/restore, or LLM configuration.

Do not delete or weaken existing tests to make CI pass. If a test could not be run locally, state the exact reason in the PR description.

## Common Development Commands

See [BUILD.md](BUILD.md) for flavor-specific build and signing instructions.

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

For iOS builds:

```bash
cd ios && pod install && cd ..
```

## Coding Style & Security Rules

- Prefer existing utilities and shared widgets over new abstractions.
- Keep journal data strictly local unless a user configures an external LLM endpoint.
- Never add hidden analytics, tracking, or silent outbound network requests.
- Never commit API keys, keystores (`*.jks`), `key-*.properties`, backup files, or personal databases.

## Working with AI Coding Agents

If you use an AI coding assistant (Claude Code, Codex, Cursor, Gemini, GitHub Copilot, etc.), please have it read `AGENTS.md` before making edits. That file is the single source of truth for repository conventions, architecture boundaries, and verification steps.

## Reporting Security Issues

Please **do not** open public issues for vulnerabilities that could expose private user data, local files, API keys, backups, or app-lock protections. Report them privately to the repository maintainers first.
