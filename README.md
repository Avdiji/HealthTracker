# HealthTracker

A calm fitness and nutrition tracker for Android, built with Flutter. Everything stays on the phone (Drift/SQLite);
backups are JSON files you export yourself.

- **Train:** exercise library, workout templates, weekly plans, a live session logger with rest timer and PR detection,
  progress charts.
- **Food:** daily log by meal where every entry stands alone, an optional "Saved" list you fill yourself, barcode
  lookup via Open Food Facts (no account),
  kcal / protein targets prefilled with Mifflin-St Jeor.
- **Today:** Day / Week / Month overview in the "Calm Timeline" design (light and dark).
- **Claude (optional, off by default):** the app runs an MCP server. A small relay in **your own** Cloudflare account
  gives Claude an HTTPS address for it. Claude can read what you share and *propose* meals, workouts, plans and more;
  nothing is saved until you approve it.

## Repository

| Path | What |
|---|---|
| `health_tracker/` | Flutter app (Android only) |
| `tools/mcp_relay/` | Cloudflare Worker relay (TypeScript) – see its README |
| `docs/` | Feature list and architecture (source of truth) |
| `mockups/` | HTML mockups; `07-*` is the locked design |

## Build the app

```sh
cd health_tracker
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter run
```

## Connect Claude

[![Deploy to Cloudflare](https://deploy.workers.cloudflare.com/button)](https://deploy.workers.cloudflare.com/?url=https://github.com/Avdiji/HealthTracker/tree/main/tools/mcp_relay)

Then open the app → **Me → Claude → Set up** and follow the wizard (deploy relay → pair phone → add the custom
connector in Claude → test).
