# CLAUDE.md – HealthTracker

Fitness & nutrition tracker written in Flutter. **Status: v0.1 implemented** (app in `health_tracker/`, relay in
`tools/mcp_relay/`). Not yet tested on a device.

## Read first
- `docs/Featurelist.md`: every feature, with IDs (F-WO, F-PR, F-NU, F-FS, F-DI, F-IM, F-AI, F-DS, F-AP) and priorities (MVP / v1.x / Later)
- `docs/Filestructure.md`: architecture, the full `lib/` tree, packages and conventions

These two docs are the source of truth. Keep them in sync when decisions change.

## Working rules (from the user)
- **Never write code** (including scaffolding or `fvm flutter create`) **without the user's explicit approval.**
  Propose first, then wait for a "go".
- Ask before big or irreversible decisions. Don't add features or providers the user has ruled out (see below).
- Use the **fvm**-pinned Flutter for every Flutter/Dart command (`fvm flutter …`, `fvm dart …`).

## Fixed decisions (don't re-litigate)
- **Platform:** Android only. No iOS, HealthKit or iOS-specific code.
- **Storage:** local only (Drift/SQLite). No account, no cloud storage. Backups are JSON export/import (merge | replace).
- **App location:** the Flutter app lives in `health_tracker/`. The Cloudflare relay lives in `tools/mcp_relay/` (TypeScript Worker).
- **Architecture:** MVVM-ish with Riverpod, modelled on https://github.com/Avdiji/flutter_supabase_login:
  `config/`, `core/<feature>/{domain,data,state}`, `presentation/<screen>/`, `services/`, `utils/`.
  `final class` by default, use cases as callable classes, a provider declared next to each impl, pure-Dart `domain/`.
- **AI = Claude only, optional, off by default.** No API keys, no other providers (no ChatGPT/OpenAI, Gemini or Ollama),
  no manual copy-paste round-trip, no in-app chat, no PC bridge, no Tailscale/Pi setup.
  - The app runs an **MCP server**. A **stateless Cloudflare Worker relay** in the user's own account gives Claude
    a public HTTPS endpoint. The phone keeps an outgoing WebSocket to it through an Android foreground service.
  - The user adds the relay URL as a **custom connector** on claude.ai (Free plan: 1 custom connector; Pro/Max fine).
  - **"Ask Claude" hand-off buttons** (F-AI-08) are approved: they share the photo or file plus an instruction to the
    Claude app, and the result returns through MCP.
  - The in-app **setup wizard** (F-AI-07) guides the user through the connector setup.
- **Approval gate (F-AP):** nothing AI-generated is saved without user approval. MCP tools only *read* or `propose_*`.
  Only `ApproveProposalUseCase` writes approved proposals.
- **Training:** no fitness plans or weekly schedule, and no time tracking (no workout clock, rest timer or durations).
  You register exercises and workouts, start one and log sets/reps/weights. Workout kcal is estimated from the logged
  sets. Manual activities live on the Train tab. Removed in DB schema 2 (`plans`, `plan_days`, rest columns).
- **Calories & targets:** burned kcal uses profile data (height, age, weight, sex). Onboarding asks for kcal/protein
  targets, prefilled by the Mifflin-St Jeor calculator, and "Ask Claude" can propose different values.
- **Food log (DB schema 3):** no food vs dish distinction and no food/dish library. Every entry stands alone (name,
  optional grams, totals, note). The user decides per entry with "Save for later" whether a copy goes to **Saved**
  (`core/saved_foods/`). Claude can't read or write Saved: it only has `propose_meal_log`, one entry per dish with
  totals and ingredients as plain text, never per-ingredient entries. Its `save` flag is dropped; only the user's
  review edit can set it.
- **Food scan:** barcode lookup through Open Food Facts works without AI and caches nothing. Photo and label scans
  go through Claude, and so does a dish described in words (the photo is optional).
- **UI design:** locked to "07 · Calm Timeline" (`mockups/07-calm-timeline.html`, spec in `docs/Filestructure.md` §7).
  Sparse screens, light + dark themes, Day/Week/Month overview. Don't re-propose other styles.
  Reuse the shared widgets and follow the component rules in §7 (one delete convention, always confirmed).
- **File import:** JSON/CSV are parsed in the app. PDF/HTML/images go to Claude through the hand-off.

## Toolchain notes
- fvm lives in `C:\ProgramData\chocolatey\bin` (not on PATH in every shell). Flutter 3.47.8 / Dart 3.13 (`.fvmrc`).
- Dart 3.13: no `final` on parameters.
- Android: compileSdk 37 (flutter_local_notifications 23); `kotlin.incremental=false` because the pub cache (C:) and
  the project (E:) are on different drives.
- Checks: `fvm dart format lib test`, `fvm flutter analyze`, `fvm flutter test`; relay: `npm test`, `npx tsc --noEmit`
  in `tools/mcp_relay`. CI enforces all of them (format, analyze infos included).
- App icon/splash: `python tools/branding/make_icon.py`, then `fvm dart run flutter_launcher_icons` and
  `fvm dart run flutter_native_splash:create` in `health_tracker/` (configs: `flutter_launcher_icons.yaml`,
  `flutter_native_splash.yaml`).
- Releases: pushing tag `vX.Y.Z` runs `.github/workflows/release.yml` (checks → APK → GitHub release). Version comes
  from the tag. Release signing via `android/key.properties` / repo secrets, see `docs/Filestructure.md` §6b.

## Suggested next steps (each needs user approval)
1. Run on a device: onboarding, logging, session logger, backup round trip.
2. Deploy the relay to the user's Cloudflare account and test the connector with Claude end to end.
3. Widget tests, share-into-app (receive files), Health Connect import (later).
