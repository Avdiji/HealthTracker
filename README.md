# HealthTracker

A calm fitness and nutrition tracker for Android, built with Flutter. Everything stays on the phone (Drift/SQLite);
backups are JSON files you export yourself.

- **Train:** exercise library, workout templates, a session logger with PR detection,
  progress charts.
- **Food:** daily log by meal where every entry stands alone, an optional "Saved" list you fill yourself, barcode
  lookup via Open Food Facts (no account),
  kcal / protein targets prefilled with Mifflin-St Jeor.
- **Today:** Day / Week / Month overview in the "Calm Timeline" design (light and dark).
- **Languages:** English, German, French, Spanish and Italian, chosen at the first start.
- **AI (optional, off by default):** Claude, ChatGPT, Mistral or Ollama with **your own API key**. It logs meals from a
  photo or a description, reads files, answers questions and *proposes* new entries, changes and deletions; nothing is
  saved until you approve it. Requests can be dictated.

## Repository

| Path | What |
|---|---|
| `health_tracker/` | Flutter app (Android only) |
| `docs/` | Feature list and architecture (source of truth) |
| `mockups/` | HTML mockups; `07-*` is the locked design |

## Build the app

```sh
cd health_tracker
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter run
```

## Use AI

Choose a provider during onboarding or in **Me → AI assistant**, and enter an API key from its website (for your own
Ollama server, its address). API use is billed by the provider and is not part of a Claude Pro or ChatGPT Plus
subscription. The key stays in the phone's secure storage and is never part of a backup.
