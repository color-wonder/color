<h1 align="center">C.O.L.O.R.</h1>

<p align="center">
  A local-first, open-source AI journal &amp; personal knowledge workspace.<br/>
  Capture everyday fragments effortlessly, and let collaborating AI agents turn them into cards, notes, todos, mood trends, and lasting insights.
</p>

<p align="center">
  <a href="https://color-wonder.github.io/color/">Website</a> ·
  <a href="README.md">English</a> | <a href="README_CN.md">简体中文</a>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0"></a>
  <img src="https://img.shields.io/badge/platform-Android%20%7C%20iOS-lightgrey?style=flat-square" alt="Platform: Android | iOS">
  <img src="https://img.shields.io/badge/storage-local--first-2e7d32?style=flat-square" alt="Local-First">
</p>

---

## Overview

**C.O.L.O.R.** is an open-source, local-first AI journal and personal productivity app built with Flutter. Instead of asking you to draft long diary entries every night, it lets you drop quick fragments (text, photos, or voice notes) whenever a thought occurs. Behind the scenes, a multi-agent workflow organizes those fragments into structured timeline cards, updates your knowledge base, tracks todos and goals, summarizes your moods, and pairs you with customizable AI companions.

**Local-first by design:** Your notes, media, schedules, and knowledge stay on your device as local SQLite records and plain Markdown/YAML files. C.O.L.O.R. does not run a cloud backend to store your journal. When you want AI features, you connect your own LLM provider (OpenAI, Claude, Gemini, DeepSeek, local Ollama, or any OpenAI-compatible endpoint) and requests go straight from your phone to that provider.

## Key Features

### Multi-Agent Organization
- **Orchestrated AI workflow**: A conversational coordinator delegates work across focused skills and child agents for timeline cards, P.A.R.A. knowledge filing, todos & goals, mood summaries, scheduling, diagnostics, comments, and long-term memory.
- **Structured timeline cards**: Automatically picks an appropriate layout (quick snippet, article, quote, task, event, person, place, metric, gallery, and more) while keeping your original text intact.
- **In-place rich editing**: Edit quick notes and cards inline with rich text formatting, debounced auto-save, and optional AI polishing.
- **Search, tagging & summaries**: Automatic tagging and cross-linking, full-text search, collapsible calendar navigation, and on-demand or scheduled AI summaries for any date range.

### Todos, Goals & Mood Journal
- **Unified bottom bar**: Five balanced tabs — Records, Todos, Mood Journal, Knowledge Base, and AI — plus a quick-capture button.
- **Daily & long-term tasks**: Drag-to-reorder items, archive view, status filters (All / Pending / Completed), and a configurable "start of day" logical day boundary.
- **Goals & milestones**: Track manual progress, milestones, and follow-up cards in a dedicated goal detail view.
- **Mood tracking**: Searchable entries with monthly and yearly trend charts anchored to natural calendar days.

### Knowledge Base & Insights
- **P.A.R.A. workspace**: Organizes knowledge into Projects, Areas, Resources, and Archives using readable Markdown files.
- **Cross-record insights**: Surfaces patterns through charts (trend, bar, radar, composition, progress ring), narrative summaries, maps/routes, and photo galleries.

### AI Companions & Character Skills
- **Persona chat**: Create or import AI characters (including SillyTavern V2 JSON + PNG cards) with distinct voices and backgrounds.
- **Auto-commentary & memory**: Characters can comment on new timeline cards and maintain persistent memory across comments and 1-on-1 chats.
- **Enhanced private chat**: Supports message search, long-press copy and quote replies, image sending, and skill file management (`SKILL.md` / `.zip` packages).

### Themes, Widgets & Data Portability
- **Adaptive appearance**: Classic, Eye Care (default), Night, and Follow System modes with instant hot-switching.
- **Android home-screen widget**: Multi-instance "C.O.L.O.R. Card" widget supporting quick notes, todos, and goals.
- **Export without lock-in**: Export any date range as a zip archive containing readable Markdown, CSV, and images via the system share sheet.
- **Backup & restore**: Full local backup and restore, with an optional device-local toggle if you want backups to carry your AI provider config (credentials are excluded by default).
- **Local privacy lock**: Optional biometric app lock powered by your operating system.

## Supported LLM Providers

C.O.L.O.R. follows a bring-your-own-model approach. You can configure different models per agent:

| Provider | Protocol / API | Notes |
| --- | --- | --- |
| OpenAI | Chat Completions / Responses API | Official API or custom base URL |
| Anthropic Claude | Claude API | Official or compatible endpoints |
| Google Gemini | Gemini API | Official API |
| DeepSeek | OpenAI-compatible | Cloud API |
| Kimi (Moonshot), Qwen, Doubao, GLM | OpenAI-compatible | Major regional providers |
| MiniMax, Xiaomi MIMO | Anthropic-compatible | Compatible endpoints |
| OpenRouter | OpenAI-compatible | Multi-model aggregator |
| Ollama | OpenAI-compatible (local) | Fully offline on your own hardware |
| Custom OpenAI-compatible | OpenAI-compatible | Supports self-signed HTTPS if enabled |

## Getting Started

### Configure an LLM
1. Open the personal center and go to **Model Configuration**.
2. Choose a provider and fill in your API key, endpoint URL, and model name.
3. Optionally assign different models to specific agents.
4. Prefer to start without AI? You can record locally first and configure a model later from the welcome card or settings.

### Optional Location Context
You can optionally attach city/district/neighborhood context to AI conversations using device GPS (no IP geolocation):
1. Open **Personal Center → Settings → Location**.
2. Enable attaching location context and choose a reverse-geocoding provider (OpenStreetMap/Nominatim requires no key; Amap requires your own Web Service API key).

### Custom Agents & Skills
C.O.L.O.R. adopts the open [Agent Skills](https://agentskills.io) format (`SKILL.md`). Custom agents can plug into the same event bus, run with their own prompt, model, workspace, and JS scripts, and trigger synchronously or as retriable background tasks.

## Development

For flavor definitions, signing configs, and release commands, see [BUILD.md](BUILD.md).

### Prerequisites
- Flutter SDK (`>=3.6.0 <4.0.0`, tested with 3.41.9)
- JDK 17 & Android Studio (for Android builds)
- Xcode 15+ (for iOS builds)

### Quick Start

```bash
git clone https://github.com/color-wonder/color.git
cd color
flutter pub get
flutter run --flavor cnDev
```

For Android local development, use `globalDev` or `cnDev` so package IDs and app data stay isolated from release builds.

### Project Layout

```text
lib/
├── agent/          # SuperAgent, child agents, character chat, skills, prompt registry
├── config/         # App configuration, flavor detection, dependency injection
├── data/           # Repositories, services, ColorRouter facade
├── db/             # Drift (SQLite) schema and generated code
├── domain/         # Domain models
├── l10n/           # 18 ARB localization files and generated delegates
├── llm_client/     # Provider-agnostic LLM client layer
├── routing/        # GoRouter navigation definitions
├── ui/             # Presentation layer (MVVM + Provider)
└── utils/          # Shared helpers (Result, Command, logging, etc.)
plugins/
└── agent_background_android/  # Local Android background execution plugin
```

### Common Checks

```bash
flutter analyze
flutter test
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
```

## Contributing

Contributions such as bug reports, documentation updates, translations, tests, and focused pull requests are welcome. Please review [CONTRIBUTING.md](CONTRIBUTING.md) before starting large changes.

## Privacy

C.O.L.O.R. stores your journal data locally and includes no tracking or advertising SDKs. Read the full policy in [PRIVACY_POLICY.md](PRIVACY_POLICY.md) (Chinese: [PRIVACY_POLICY_CN.md](PRIVACY_POLICY_CN.md)).

## License

This project is released under the **GPL-3.0 License**. See [LICENSE](LICENSE) for full terms.
