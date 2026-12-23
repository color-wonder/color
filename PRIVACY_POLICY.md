# Privacy Policy

Effective date: 2026-12-24

## 1. Summary

**C.O.L.O.R.** ("the App") is a local-first AI journal and personal knowledge application. This document describes what data the App accesses, how that data is processed on your device, and the limited circumstances in which information may leave your device.

## 2. Local-First Data Handling

All content you create inside C.O.L.O.R. — including text notes, photos, voice recordings, timeline cards, todos, goals, mood entries, knowledge base files, and AI-generated summaries — is saved locally on your device.

C.O.L.O.R. does not operate a proprietary cloud backend and does not upload, collect, or store your personal journal data on servers controlled by the project maintainers.

## 3. External LLM & Optional Services

C.O.L.O.R. communicates with external AI model services **only** after you configure a provider and API key (or custom endpoint). Depending on your configuration, supported providers include OpenAI, Anthropic Claude, Google Gemini, DeepSeek, Kimi (Moonshot), Aliyun Qwen, Volcengine (Doubao/Seed), Zhipu GLM, MiniMax, Xiaomi MIMO, OpenRouter, and custom OpenAI-compatible services.

If you run a local model (such as Ollama on your own machine or LAN), data stays within your chosen environment and is not sent to a public cloud vendor.

When you invoke AI features through a third-party cloud provider, the App may send the minimum relevant context directly from your device to that provider:

- Text you type or transcribe (notes, chat messages, voice transcripts)
- Photo metadata and on-device OCR text attached to a record
- Optional health/fitness summaries (only if health data access is enabled)
- Relevant timeline card, todo, goal, mood, or knowledge context needed to answer your request or generate insights

Requests are sent straight from your device to the provider you configured; C.O.L.O.R. does not relay or archive your prompts on any intermediary server. Please review your chosen provider's privacy policy for how it handles API traffic.

If you optionally enable reverse geocoding for location context in AI chat, coordinates are sent only to the geocoding service you choose (OpenStreetMap/Nominatim or Amap with your own API key).

## 4. Device Permissions

The App requests permissions only when corresponding features are used. Data accessed via these permissions is stored and processed locally unless you explicitly send related content to an external LLM provider:

- **Camera**: Capture photos for your records or chats.
- **Microphone**: Record voice notes.
- **Photo Library / Media**: Attach existing images to notes, cards, or character chats.
- **Location**: Read GPS metadata embedded in photos and optionally pick a place on the map or attach city-level context to AI chat. The App does not track your location continuously in the background.
- **Calendar / Reminders**: Write events or reminders to the system when you ask the AI assistant to schedule them.
- **Health & Fitness (Health Connect / HealthKit)**: Read fitness metrics (such as steps, heart rate, sleep, weight, active energy, and workouts) only when you explicitly enable the feature.
- **Activity Recognition**: Count steps locally via the device pedometer as a fallback.
- **Biometrics (Fingerprint / Face ID)**: Authenticate App Lock locally. Biometric templates are managed strictly by the OS and are never accessible to C.O.L.O.R.
- **Notifications**: Deliver local reminders and background task status updates without external push servers.
- **Storage / Files**: Store your local SQLite database, workspace files, backups, and exports. On Android 11+, choosing a custom workspace directory requires All Files Access (`MANAGE_EXTERNAL_STORAGE`); this permission is unnecessary when using default app storage.
- **Internet / Network**: Connect only to the external LLM, reverse-geocoding, or custom skill endpoints that you choose to configure.

## 5. On-Device Processing

These capabilities run locally on your device without transmitting data to third parties:

- OCR text recognition and image labeling (on-device ML Kit)
- Photo EXIF metadata extraction
- Local database storage (SQLite via Drift) and Markdown/YAML workspace files
- Step counting via the device pedometer
- Local zip export (Markdown, CSV, and images)

## 6. Analytics, Telemetry & Advertising

C.O.L.O.R. does **not** embed third-party analytics, behavioral tracking, crash-telemetry upload, or advertising SDKs.

## 7. Backup, Retention & Deletion

- **Retention**: Because data lives solely on your device, it remains there until you modify or delete it.
- **Optional AI config in backups**: Backups exclude API keys and sensitive credentials by default. Only if you explicitly turn on the device-local **"Include AI config in backup"** toggle will LLM client configurations be written into the backup archive. Store such backups securely and do not share them publicly.
- **Deleting individual items**: You can delete individual notes, cards, tasks, goals, mood logs, or knowledge entries inside the App.
- **Deleting all data**: You can erase the local workspace and settings via the reset/delete option in Settings, or clear app storage / uninstall C.O.L.O.R. from system settings.
- **Provider-side data**: Any content previously sent to a third-party LLM provider is governed by that provider's retention and deletion policies.

## 8. Children's Privacy

C.O.L.O.R. is not directed at children under 13 (or 14 in mainland China) and does not knowingly collect personal information from minors.

## 9. Policy Updates

This policy may be revised as C.O.L.O.R. evolves. Updates will be reflected in this repository file along with a revised effective date.

## 10. Contact

For privacy questions or security reports, please reach out to the maintainer of your distribution channel or open a private report on your repository host:

- Maintainer / Project: C.O.L.O.R. (https://github.com/Zhishicueshi/color)
- Contact: 837401300@qq.com
