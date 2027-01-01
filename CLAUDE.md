# CLAUDE.md – FitRep

Fitness & nutrition tracker written in Flutter. **Status: v0.1 implemented** (app in `health_tracker/`).

## Read first
- `docs/Featurelist.md`: every feature, with IDs (F-WO, F-PR, F-NU, F-FS, F-DI, F-IM, F-AI, F-DS, F-AP, F-HW) and priorities (MVP / v1.x / Later)
- `docs/Filestructure.md`: architecture, the full `lib/` tree, packages and conventions

These two docs are the source of truth. Keep them in sync when decisions change.

## Working rules (from the user)
- **Never write code** (including scaffolding or `fvm flutter create`) **without the user's explicit approval.**
  Propose first, then wait for a "go".
- Ask before big or irreversible decisions. Don't add features or providers the user has ruled out (see below).
- Use the **fvm**-pinned Flutter for every Flutter/Dart command (`fvm flutter …`, `fvm dart …`).

## Fixed decisions (don't re-litigate)
- **Name:** the app is called **FitRep** (renamed from HealthTracker). Only the visible name changed: the application ID
  (`app.healthtracker.health_tracker`), Dart package, database name and backup format marker (`healthtracker-backup`) stay,
  so updates and old backups keep working.
- **Platform:** Android only. No iOS, HealthKit or iOS-specific code.
- **App icon:** kettlebell (shape: `mockups/icons/round6/42-shine.svg`), off-white with a mint grip on the app's accent teal, drawn by
  `tools/branding/make_icon.py`. Only calm theme colours: no black, no coral, no white background (user's choice).
- **Storage:** local only (Drift/SQLite). No account, no cloud storage, also not through Android's Google backup
  (`data_extraction_rules.xml`, `backup_rules.xml`; only a direct phone-to-phone transfer takes the database). Backups are JSON export/import (merge | replace).
- **App location:** the Flutter app lives in `health_tracker/`.
- **Architecture:** MVVM-ish with Riverpod, modelled on https://github.com/Avdiji/flutter_supabase_login:
  `config/`, `core/<feature>/{domain,data,state}`, `presentation/<screen>/`, `services/`, `utils/`.
  `final class` by default, use cases as callable classes, a provider declared next to each impl, pure-Dart `domain/`.
- **AI = the user's own API key, optional, off by default.** Providers: Claude, ChatGPT (OpenAI), Mistral, Ollama (own server
  or ollama.com). The app calls them directly (`services/client/ai/`, plain Dio, no SDKs) and runs the tools itself.
  - One key per provider in secure storage, never logged, exported or put in messages. Switching needs no re-entry.
  - Asked in the last onboarding step ("No AI" is the default), changed in Me → AI assistant.
  - **"Ask AI"**: buttons (F-AI-08) and a free screen (F-AI-12). Everything happens in the app, no redirects to other apps.
    Conversations are not stored.
  - **Dictation** (F-AI-15): a microphone in every field that goes to the AI, through the phone's own speech recognition
    (`speech_to_text`) in the app's language. Tap = stops by itself after a pause (must stay), hold = listens until the release. Never sends by itself.
  - Removed on user request: MCP server for outside apps, Cloudflare relay, pairing, background service, Claude app hand-off.
- **Approval gate (F-AP):** nothing AI-generated is saved without user approval. AI tools only *read* or `propose_*`.
  Only `ApproveProposalUseCase` writes approved proposals. The AI may also propose edits and deletions of existing records
  (`propose_edit`, `propose_delete`); the app adds the current record itself and refuses when it changed meanwhile.
  Everything in a proposal can be edited before approval (`presentation/approvals/widgets/payload_field.dart` lists the fields).
- **Training:** no time tracking (no workout clock, rest timer or durations). You register exercises and workouts, start
  one and log sets/reps/weights. Past workouts are added and logged ones corrected in the log editor (F-WO-15). Workout kcal is estimated from the logged sets. Single exercises are logged without a workout (F-WO-16),
  also runs and rides. Manual activities were removed on user request (DB schema 7); don't bring them back.
- **Planned workouts (DB schema 5):** optional, set per workout in its editor: weekdays, every N days, or the one shared
  repeating order with rest days. No planning section or calendar; on its day a workout is proposed in the Overview. Missed ones
  get a notification the next morning and can be skipped or moved; the order always stays the same. The AI may propose
  plans (`propose_workout_plan`), behind the approval gate like everything else. Details: `docs/Filestructure.md` §6c.
- **Training check (F-WO-14, DB schema 6):** the AI goes through every exercise with enough data and proposes more (or less)
  intensity or other exercises, only where needed, also considering profile, body weight, energy intake (weekly averages,
  cheat days) and the workout plan (rest days, missed workouts), which it never changes. The same check re-evaluates the
  calorie and protein targets. It runs by button in the Overview or automatically after a workout. Automatic is off
  by default, at most every 7 days, and needs 3 logged workouts of an exercise. Details: `docs/Filestructure.md` §6d.
- **Calories & targets:** burned kcal uses profile data (height, age, weight, sex). Onboarding asks for kcal/protein
  targets, prefilled by the Mifflin-St Jeor calculator, and "Ask AI" can propose different values.
- **Food log (DB schema 3):** no food vs dish distinction and no food/dish library. Every entry stands alone (name,
  optional grams, totals, note). The user decides per entry with "Save for later" whether a copy goes to **Saved**
  (`core/saved_foods/`). The AI can't read or write Saved. It logs food with `propose_meal_log`, one entry per dish with
  totals and ingredients as plain text, never per-ingredient entries. Its `save` flag is dropped; only the user's
  review edit can set it.
- **Logging food and workouts:** only in the Overview, for today and any past day. The Food tab is statistics, Train → History and Saved
  have no log button. Starting a workout stays on the Train tab.
- **Food scan:** barcode lookup through Open Food Facts works without AI and caches nothing. Photo and label scans
  go through the AI, and so does a dish described in words (the photo is optional).
- **UI design:** locked to "07 · Calm Timeline" (`mockups/07-calm-timeline.html`, spec in `docs/Filestructure.md` §7).
  Sparse screens, light + dark themes, Day/Week/Month in the Overview tab. Don't re-propose other styles.
  Reuse the shared widgets and follow the component rules in §7 (one delete convention, always confirmed).
- **Home-screen widgets (F-HW):** Workout, Statistics, Month, Muscle balance, plus two sets ("Day page", "Progress
  page") and Me → Widgets. Design: `mockups/07-widgets.html`. They save without opening the app and always follow the
  phone's light/dark mode, never the app's theme. Muscle balance is coral in four shades, no grey. No weigh-in or food
  widget (removed on user request).
  Details: `docs/Filestructure.md` §6e.
- **Languages:** English, German, French, Spanish and Italian (ARB files in `lib/l10n/`, see `docs/Filestructure.md` §6). Chosen in the first
  onboarding step, changed in Me → Settings; without a choice the app follows the phone. No fixed texts in Dart code.
  Everything the AI or the database sees stays language-independent (English).
- **File import:** JSON/CSV are parsed in the app. PDF/HTML/images are read by the AI.

## Toolchain notes
- fvm lives in `C:\ProgramData\chocolatey\bin` (not on PATH in every shell). Flutter 3.47.8 / Dart 3.13 (`.fvmrc`).
- Dart 3.13: no `final` on parameters.
- Android: compileSdk 37 (flutter_local_notifications 23); `kotlin.incremental=false` because the pub cache (C:) and
  the project (E:) are on different drives.
- Checks: `fvm dart format lib test`, `fvm flutter analyze`, `fvm flutter test`. CI enforces all of them (format, analyze infos included).
- App icon/splash: `python tools/branding/make_icon.py`, then `fvm dart run flutter_launcher_icons` and
  `fvm dart run flutter_native_splash:create` in `health_tracker/` (configs: `flutter_launcher_icons.yaml`,
  `flutter_native_splash.yaml`).
- Releases: pushing tag `vX.Y.Z` runs `.github/workflows/release.yml` (checks → APK → GitHub release). Version comes
  from the tag. Release signing via `android/key.properties` / repo secrets, see `docs/Filestructure.md` §6b.

## Suggested next steps (each needs user approval)
1. Run on a device: onboarding, logging, session logger, backup round trip.
2. Test each AI provider with a real key (photo, PDF, edit, deletion).
3. Widget tests, share-into-app (receive files), Health Connect import (later).
