# CLAUDE.md – HealthTracker

Fitness & nutrition tracker written in Flutter. **Status: planning only. No code exists yet.**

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
- **Calories & targets:** burned kcal uses profile data (height, age, weight, sex). Onboarding asks for kcal/protein
  targets, prefilled by the Mifflin-St Jeor calculator, and "Ask Claude" can propose different values.
- **Food scan:** barcode lookup through Open Food Facts works without AI. Photo and label scans go through Claude.
- **UI design:** locked to "07 · Calm Timeline" (`mockups/07-calm-timeline.html`, spec in `docs/Filestructure.md` §7).
  Sparse screens, light + dark themes, Day/Week/Month overview. Don't re-propose other styles.
- **File import:** JSON/CSV are parsed in the app. PDF/HTML/images go to Claude through the hand-off.

## Suggested next steps (each needs user approval)
1. Scaffold `health_tracker/` with fvm (Android only) and the folder skeleton from `docs/Filestructure.md`.
2. Core MVP without AI: exercises → workouts → plans → session logger → nutrition/foods/dishes → progress → backup.
3. Approvals module, then the MCP server + `tools/mcp_relay`, then the setup wizard.
