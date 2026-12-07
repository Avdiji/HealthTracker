# HealthTracker – File Structure

> Flutter (managed via **fvm**) · **Android only** · local-only persistence (Drift/SQLite) ·
> optional AI through the user's own **Claude** account (MCP server in the app + stateless Cloudflare relay).
> The architecture follows the reference project
> [Avdiji/flutter_supabase_login](https://github.com/Avdiji/flutter_supabase_login) (MVVM-ish, Riverpod).

---

## 1. Architecture Overview

```
┌──────────────────────────────────────────────────────────────────────────┐
│ View        lib/presentation/<screen>/          ConsumerWidgets, no logic  │
│               │ ref.watch / ref.read                                       │
│               ▼                                                            │
│ ViewModel   lib/core/<feature>/state/            (Async)Notifier + Provider │
│               │ calls                                                      │
│               ▼                                                            │
│ Domain      lib/core/<feature>/domain/           entities, repo interfaces, │
│               │                                  use cases (pure Dart)      │
│               ▼ implemented by                                             │
│ Data        lib/core/<feature>/data/             *_repo_impl + Provider     │
│               │ uses                              (DTO/row ⇄ entity mapping)│
│               ▼                                                            │
│ Services    lib/services/                        Drift DB, MCP server +    │
│                                                  relay connection, Open    │
│                                                  Food Facts, files, camera │
└──────────────────────────────────────────────────────────────────────────┘

MCP tool calls enter from the side:
  relay ─► services/mcp (JSON-RPC) ─► core/assistant/data/tools ─► use cases of the other features
```

**Rules**

- Dependencies point **inwards/downwards only**: `presentation → state → domain ← data → services`.
- `domain/` is pure Dart: no Flutter, Drift, Dio or Riverpod imports.
- Dependency injection via **Riverpod**. Each implementation file declares its own provider next to the class
  (as in the reference's `auth_repo_impl.dart`). `main.dart` overrides providers that need async init
  (e.g. the database).
- Services return DTOs (`*_in.dart`) or Drift rows. The data layer maps them to domain entities.
- **MCP tools are thin adapters.** They validate input, call existing use cases and serialize the result. They hold
  no business logic of their own.
- **AI approval gate:** MCP tools can only *read* or *create proposals*. Only `ApproveProposalUseCase`
  (`core/approvals/`) commits a proposal, and only after the user confirms it in the review UI.
  See [Featurelist F-AP](Featurelist.md#9-ai-approval-gate-f-ap).

---

## 2. Repository Root

```
HealthTracker/
├── README.md                       # overview + "Deploy to Cloudflare" button for the relay (F-AI-12)
├── mockups/                        # HTML UI mockups; 07-calm-timeline.html is the locked design (§7)
├── docs/
│   ├── Featurelist.md              # feature catalogue & priorities
│   └── Filestructure.md            # this file
├── tools/
│   └── mcp_relay/                  # F-AI-04: stateless Cloudflare Worker, deployed to the user's own account
│       ├── README.md               # deploy steps (wrangler / one-click), pairing, security notes
│       ├── package.json
│       ├── wrangler.toml           # Worker + Durable Object binding, no KV/D1/R2 (nothing stored)
│       ├── tsconfig.json
│       ├── src/
│       │   ├── index.ts            # routes: /pair, /device (phone WebSocket), /mcp/<token> (assistant), /health
│       │   ├── device_session.ts   # Durable Object: holds the phone's WebSocket in memory, forwards JSON-RPC
│       │   │                       #   requests/responses, correlates IDs, timeouts → "HealthTracker offline"
│       │   ├── mcp_endpoint.ts     # MCP Streamable HTTP endpoint the assistant talks to
│       │   ├── auth.ts             # device secret + connector token checks (v1.x: OAuth with approval on the phone)
│       │   └── errors.ts
│       └── test/                   # vitest + Workers test pool (miniflare)
└── health_tracker/                 # the Flutter app
    ├── .fvmrc                      # pinned Flutter version (fvm)
    ├── .gitignore
    ├── analysis_options.yaml       # flutter_lints + project rules
    ├── pubspec.yaml
    ├── android/                    # incl. foreground-service + notification permissions in AndroidManifest.xml
    ├── assets/
    │   ├── images/
    │   │   └── setup_guide/        # screenshots for the Claude connector setup steps
    │   ├── icons/
    │   └── seed/                   # default exercise library (JSON)
    ├── lib/                        # see §3
    └── test/                       # see §4
```

---

## 3. `lib/`

```
lib/
├── main.dart                         # init bindings, open DB, ProviderScope(overrides), runApp
├── app.dart                          # MaterialApp: theme, routes, initialRoute
│
├── config/
│   ├── adaptives.dart                # responsive sizing helpers
│   ├── constants.dart                # app-wide constants (limits, defaults, schema version, MCP protocol version)
│   ├── routes.dart                   # final class Routes { named routes map }
│   └── theme.dart                    # AppTheme.light / AppTheme.dark
│
├── core/                             # one folder per feature: domain / data / state
│   ├── exercises/                    # user-defined exercises
│   │   ├── domain/
│   │   │   ├── exercise_entity.dart          # name, muscle groups, tracking type (reps×weight | time | distance), unit
│   │   │   ├── exercise_repo.dart            # abstract interface
│   │   │   └── exercise_usecases.dart        # Create/Update/Delete/List exercises
│   │   ├── data/
│   │   │   └── exercise_repo_impl.dart       # + exerciseRepoProvider
│   │   └── state/
│   │       └── exercise_provider.dart        # ExerciseListNotifier (ViewModel)
│   │
│   ├── workouts/                     # workout templates (ordered exercises + targets)
│   │   ├── domain/   workout_entity.dart, workout_exercise_entity.dart, workout_repo.dart, workout_usecases.dart
│   │   ├── data/     workout_repo_impl.dart
│   │   └── state/    workout_provider.dart, workout_editor_provider.dart
│   │
│   ├── plans/                        # fitness plans: weekly schedule of workouts, duration, goal
│   │   ├── domain/   plan_entity.dart, plan_day_entity.dart, plan_repo.dart, plan_usecases.dart
│   │   ├── data/     plan_repo_impl.dart
│   │   └── state/    plan_provider.dart, active_plan_provider.dart
│   │
│   ├── sessions/                     # logged workouts (sessions + set logs, kcal burned)
│   │   ├── domain/   session_entity.dart, set_log_entity.dart, session_repo.dart, session_usecases.dart
│   │   ├── data/     session_repo_impl.dart
│   │   └── state/    active_session_provider.dart, session_history_provider.dart
│   │
│   ├── body/                         # body weight & measurements
│   │   ├── domain/   body_entry_entity.dart, body_repo.dart, body_usecases.dart
│   │   ├── data/     body_repo_impl.dart
│   │   └── state/    body_provider.dart
│   │
│   ├── progress/                     # read-only aggregations for charts (and get_progress tool)
│   │   ├── domain/   progress_point_entity.dart, personal_record_entity.dart,
│   │   │             progress_repo.dart, progress_usecases.dart   # volume, est. 1RM, PRs, streaks, trends
│   │   ├── data/     progress_repo_impl.dart
│   │   └── state/    progress_provider.dart
│   │
│   ├── foods/                        # food items (per-100 g macros, barcode, source)
│   │   ├── domain/   food_entity.dart, food_repo.dart, food_usecases.dart
│   │   ├── data/     food_repo_impl.dart
│   │   └── state/    food_search_provider.dart
│   │
│   ├── dishes/                       # saved dishes = foods + portions, computed macros
│   │   ├── domain/   dish_entity.dart, dish_ingredient_entity.dart, dish_repo.dart, dish_usecases.dart
│   │   ├── data/     dish_repo_impl.dart
│   │   └── state/    dish_provider.dart, dish_editor_provider.dart
│   │
│   ├── nutrition/                    # daily log, goals, energy balance (in vs out)
│   │   ├── domain/   food_log_entry_entity.dart, daily_summary_entity.dart, nutrition_goal_entity.dart,
│   │   │             nutrition_repo.dart, nutrition_usecases.dart,
│   │   │             energy_calculator.dart     # BMR (Mifflin-St Jeor), TDEE, goal adjustment, protein g/kg,
│   │   │                                        #   profile-corrected workout kcal (used by sessions/ too)
│   │   ├── data/     nutrition_repo_impl.dart
│   │   └── state/    daily_log_provider.dart, nutrition_goal_provider.dart
│   │
│   ├── food_scan/                    # barcode → local DB → Open Food Facts (no AI)
│   │   ├── domain/   scan_result_entity.dart, food_scan_repo.dart, food_scan_usecases.dart
│   │   ├── data/     food_scan_repo_impl.dart
│   │   └── state/    food_scan_provider.dart
│   │
│   ├── imports/                      # structured file import (JSON / CSV); other files → assistant hand-off
│   │   ├── domain/
│   │   │   ├── import_source_entity.dart     # file meta: name, mime type, size, local copy path
│   │   │   ├── import_kind.dart              # plan | workout template | workout log | health plan | meal plan | dish | body | backup
│   │   │   ├── import_repo.dart
│   │   │   └── import_usecases.dart          # Pick/Receive file → route (parse | hand off) → preview → save
│   │   ├── data/
│   │   │   ├── import_repo_impl.dart
│   │   │   └── parsers/
│   │   │       ├── import_parser.dart        # interface: canParse(source) / parse(content)
│   │   │       ├── native_json_parser.dart   # own export format
│   │   │       └── csv_parser.dart           # tabular workout/food/body logs with column mapping
│   │   └── state/
│   │       └── import_provider.dart          # ImportNotifier: progress, detected kind, errors
│   │
│   ├── approvals/                    # the AI approval gate
│   │   ├── domain/
│   │   │   ├── proposal_entity.dart          # Proposal<T>: kind, payload, origin (Claude tool name),
│   │   │   │                                 #   hand-off ID + source file, created at, status (pending/approved/rejected)
│   │   │   ├── proposal_repo.dart
│   │   │   └── proposal_usecases.dart        # Create (from tools), List pending, Edit, Approve (commit), Reject
│   │   ├── data/
│   │   │   ├── proposal_repo_impl.dart       # pending proposals stored as JSON in DB (survive restarts)
│   │   │   └── proposal_committer.dart       # routes approved payloads to plan/workout/session/food/dish/body/goal repos
│   │   └── state/
│   │       ├── pending_proposals_provider.dart  # inbox badge count + list
│   │       └── proposal_review_provider.dart    # editable working copy of one proposal
│   │
│   ├── assistant/                    # Claude integration via MCP (F-AI)
│   │   ├── domain/
│   │   │   ├── assistant_connection_entity.dart  # relay URL, status, mode (app-open | always), last call
│   │   │   ├── pairing_entity.dart               # device ID, secret ref, connector URL
│   │   │   ├── data_access_policy_entity.dart    # per-category read toggles, proposals on/off (F-AI-09)
│   │   │   ├── tool_call_log_entity.dart         # activity log entry (F-AI-10)
│   │   │   ├── handoff_entity.dart               # hand-off ID, kind, attached file
│   │   │   ├── assistant_repo.dart
│   │   │   └── assistant_usecases.dart           # Pair, Connect/Disconnect, RotateSecret, Revoke, HandOff, Ping
│   │   ├── data/
│   │   │   ├── assistant_repo_impl.dart
│   │   │   ├── tools/                            # MCP tool definitions = thin adapters onto feature use cases
│   │   │   │   ├── tool_registry.dart            # name → handler + JSON schema, filtered by DataAccessPolicy
│   │   │   │   ├── mcp_tool.dart                 # interface: name, description, inputSchema, call(args)
│   │   │   │   ├── system_tools.dart             # ping, server instructions (data model + approval rule)
│   │   │   │   ├── read/
│   │   │   │   │   ├── profile_tools.dart        # get_profile, get_intake_targets
│   │   │   │   │   ├── training_tools.dart       # list_exercises, list_workouts, get_active_plan, list_sessions
│   │   │   │   │   ├── progress_tools.dart       # get_progress
│   │   │   │   │   ├── nutrition_tools.dart      # get_nutrition_log, get_energy_balance, search_foods, list_dishes
│   │   │   │   │   ├── body_tools.dart           # get_body_entries
│   │   │   │   │   └── proposal_read_tools.dart  # list_pending_proposals
│   │   │   │   └── propose/
│   │   │   │       ├── training_proposal_tools.dart   # propose_exercises, propose_workout, propose_plan, propose_session_log
│   │   │   │       ├── nutrition_proposal_tools.dart  # propose_meal_log, propose_food, propose_dish
│   │   │   │       └── body_proposal_tools.dart       # propose_body_entry, propose_intake_targets
│   │   │   ├── schemas/                          # JSON schemas per proposal payload (shared with validation)
│   │   │   └── handoff/
│   │   │       └── handoff_instruction_builder.dart   # kind + hand-off ID → short prefilled instruction text
│   │   └── state/
│   │       ├── assistant_connection_provider.dart # status stream, toggle, reconnect
│   │       ├── setup_wizard_provider.dart         # wizard steps per assistant, test result (F-AI-07)
│   │       ├── data_access_provider.dart
│   │       └── tool_activity_provider.dart
│   │
│   ├── backup/                       # full JSON export / import (schema-versioned)
│   │   ├── domain/   backup_entity.dart, backup_repo.dart, backup_usecases.dart  # Export, Import (merge | replace)
│   │   ├── data/     backup_repo_impl.dart
│   │   └── state/    backup_provider.dart
│   │
│   └── settings/                     # profile, units, goals, theme
│       ├── domain/   user_profile_entity.dart, app_settings_entity.dart, settings_repo.dart, settings_usecases.dart
│       ├── data/     settings_repo_impl.dart
│       └── state/    settings_provider.dart, profile_provider.dart
│
├── presentation/
│   ├── common/
│   │   └── widgets/
│   │       ├── buttons/              # submit_button.dart, icon_action_button.dart
│   │       ├── input/                # number_input.dart, macro_input.dart, search_input.dart
│   │       ├── charts/               # line_chart_card.dart, macro_ring.dart, bar_chart_card.dart
│   │       ├── cards/                # stat_card.dart, empty_state.dart
│   │       ├── dialogs/              # confirm_dialog.dart, portion_picker_sheet.dart
│   │       └── assistant/            # ask_assistant_button.dart (hand-off, F-AI-08), assistant_badge.dart
│   │                                 #   ("added by Claude"), assistant_gate.dart (hides child if not connected)
│   ├── shell/                        # home_shell.dart: bottom navigation + approvals inbox badge
│   ├── onboarding/                   # onboarding_screen.dart: profile → goal → intake targets (calculator prefill)
│   │                                 #   → optional "connect assistant now or later"
│   ├── dashboard/                    # dashboard_screen.dart: today's plan, kcal balance, macros, pending approvals
│   ├── exercises/                    # exercise_list_screen.dart, exercise_editor_screen.dart, widgets/
│   ├── workouts/                     # workout_list_screen.dart, workout_editor_screen.dart, widgets/
│   ├── plans/                        # plan_list_screen.dart, plan_editor_screen.dart, widgets/ (incl. plan request
│   │                                 #   sheet: goal/days/equipment → hand-off)
│   ├── session/                      # active_session_screen.dart (logger + rest timer), session_history_screen.dart, widgets/
│   ├── progress/                     # progress_screen.dart, exercise_progress_screen.dart, body_screen.dart, widgets/
│   ├── nutrition/                    # daily_log_screen.dart, add_food_screen.dart, goals_screen.dart, widgets/
│   ├── food_scan/                    # barcode_scan_screen.dart, photo_capture_screen.dart (→ hand-off), widgets/
│   ├── dishes/                       # dish_list_screen.dart, dish_editor_screen.dart, widgets/
│   ├── imports/                      # import_screen.dart (pick/share-in, JSON/CSV preview, or hand-off), widgets/
│   ├── approvals/                    # approvals_inbox_screen.dart, proposal_review_screen.dart,
│   │                                 # widgets/ (per-kind editable previews: plan, workout, session, meal, dish, body, targets)
│   ├── assistant/                    # F-AI-07 / F-AI-09 / F-AI-10 / F-AI-11
│   │   ├── setup_wizard_screen.dart          # guided Claude connector steps → connection test
│   │   ├── assistant_settings_screen.dart    # status, connect toggle, mode, rotate/revoke, privacy notice
│   │   ├── data_access_screen.dart           # per-category sharing toggles
│   │   ├── activity_log_screen.dart
│   │   └── widgets/                          # step_card.dart, copy_url_field.dart, guide_screenshot.dart,
│   │                                         #   troubleshooting_tile.dart, connection_status_chip.dart
│   └── settings/                     # settings_screen.dart, backup_screen.dart, profile_screen.dart
│
├── services/
│   ├── db/
│   │   ├── app_database.dart         # Drift database + provider (overridden in main.dart)
│   │   ├── tables/                   # exercises, workouts, plans, sessions, set_logs, body_entries, foods,
│   │   │                             # dishes, dish_ingredients, food_log, proposals, import_sources,
│   │   │                             # tool_call_log, handoffs, ...
│   │   ├── daos/                     # one DAO per aggregate
│   │   └── migrations/               # schema steps per version
│   ├── mcp/                          # transport + protocol (no feature knowledge)
│   │   ├── mcp_server.dart           # JSON-RPC 2.0 dispatch: initialize, tools/list, tools/call, errors
│   │   ├── relay_connection_service.dart  # WebSocket to the relay: auth with device secret, heartbeat, backoff reconnect
│   │   ├── relay_pairing_service.dart     # /pair handshake → device ID + secret + connector URL
│   │   └── models/                   # json_rpc_request_in.dart, json_rpc_response_in.dart, tool_call_in.dart
│   ├── android/
│   │   ├── foreground_service.dart   # keeps the relay connection alive, ongoing notification + quick toggle (F-AI-05)
│   │   ├── notification_service.dart # new-proposal notifications (F-AI-13)
│   │   └── handoff_intent_service.dart    # share/intent to the Claude app with file + instruction,
│   │                                      #   clipboard fallback (F-AI-08)
│   ├── client/
│   │   ├── rest/
│   │   │   └── endpoints.dart
│   │   └── open_food_facts/
│   │       ├── off_client.dart
│   │       ├── off_client_service.dart
│   │       └── models/       off_product_in.dart
│   ├── files/
│   │   ├── file_picker_service.dart          # pick files
│   │   ├── share_intent_service.dart         # receive files shared into the app (Android share sheet)
│   │   └── file_store_service.dart           # keep originals / scan photos in app storage
│   ├── storage/
│   │   ├── secure_storage_service.dart       # device secret, connector token (flutter_secure_storage)
│   │   └── preferences_service.dart          # small settings (shared_preferences)
│   ├── device/
│   │   ├── camera_service.dart
│   │   └── barcode_scanner_service.dart
│   ├── backup/
│   │   └── json_backup_service.dart          # serialize / deserialize full DB (secrets excluded)
│   └── health/                               # (later) Health Connect import
│
└── utils/
    ├── exceptions/                   # app_exception.dart, exception_mapper.dart (centralized; also → MCP error codes)
    ├── extensions/                   # date, num, iterable helpers
    └── formatters/                   # units (kg/lb, kcal/kJ), dates, macros
```

---

## 4. `test/`

Mirrors `lib/`:

```
test/
├── core/<feature>/domain/   # use-case unit tests (fake repos)
├── core/<feature>/data/     # repo tests against in-memory Drift
├── core/approvals/          # approve/reject/commit routing; nothing persisted before approval
├── core/assistant/          # every tool: schema validation, access-policy filtering, propose_* → proposal only
├── core/imports/            # JSON/CSV parser tests with fixture files
├── services/mcp/            # JSON-RPC dispatch, reconnect logic (fake WebSocket)
├── services/                # OFF client (mocked Dio), backup service
├── presentation/            # widget tests per screen (incl. setup wizard steps)
├── fixtures/                # sample json/csv, recorded tools/call requests from Claude
└── helpers/                 # fake_relay.dart, test_database.dart, provider_overrides.dart
```

Relay tests live in `tools/mcp_relay/test/`.

---

## 5. Key Packages

| Purpose                     | Package(s)                                                        |
|-----------------------------|-------------------------------------------------------------------|
| State / DI                  | `flutter_riverpod`                                                |
| Local DB                    | `drift`, `drift_flutter`, `sqlite3_flutter_libs`, `build_runner`, `drift_dev` |
| HTTP (Open Food Facts, pairing) | `dio`                                                         |
| Relay connection            | `web_socket_channel`                                              |
| MCP protocol                | `dart_mcp` (if it fits a custom transport) or a small JSON-RPC layer of our own |
| Foreground service / notifications | `flutter_foreground_task`, `flutter_local_notifications`   |
| Hand-off / links            | `share_plus`, `android_intent_plus`, `url_launcher`               |
| Charts                      | `fl_chart`                                                        |
| Barcode / camera / gallery  | `mobile_scanner`, `image_picker`                                  |
| Files                       | `file_picker`, `receive_sharing_intent`, `path_provider`          |
| JSON schema validation      | `json_schema`                                                     |
| Secrets / prefs             | `flutter_secure_storage`, `shared_preferences`                    |
| Serialization (optional)    | `freezed`, `json_serializable`                                    |
| i18n / formatting           | `intl`                                                            |
| Lints                       | `flutter_lints`                                                   |
| Relay (`tools/mcp_relay`)   | TypeScript, `wrangler`, `vitest` + `@cloudflare/vitest-pool-workers` |

---

## 6. Conventions

- **File suffixes:** `*_entity.dart`, `*_repo.dart` (interface), `*_repo_impl.dart`, `*_usecases.dart`,
  `*_provider.dart` (Notifier + provider), `*_in.dart` (service DTO), `*_screen.dart`, `*_service.dart`,
  `*_client.dart`, `*_tools.dart` (MCP tool adapters).
- Use `final class` by default, `abstract interface class` for repo/client contracts, and `final` parameters.
- Use cases are small callable classes (`call(...)`), as in the reference's `LoginUseCase`.
- Screens only `watch` providers and call notifier methods. They hold no business logic.
- MCP tool names use `snake_case`, with the verb first (`get_`, `list_`, `search_`, `propose_`). Write-like tools are always `propose_*`.
- Anything assistant-produced shows the `AssistantBadge` and goes through `approvals/`.
- fvm workflow:
  ```sh
  cd health_tracker
  fvm flutter pub get
  fvm dart run build_runner build --delete-conflicting-outputs
  fvm flutter run
  fvm flutter test
  ```
- Relay workflow:
  ```sh
  cd tools/mcp_relay
  npm install
  npx wrangler dev      # local
  npx wrangler deploy   # to the user's Cloudflare account
  ```

---

## 7. UI Design (locked: "07 · Calm Timeline")

Reference mockup: [`mockups/07-calm-timeline.html`](../mockups/07-calm-timeline.html). The other mockups in `mockups/` were rejected and are kept for reference only.

Screen mockups in the same style share `mockups/07-kit.css` and `07-kit.js`:

| File | Screens |
|---|---|
| `07-food.html` | Food log · add food (search) · barcode → portion · quick add · dish |
| `07-claude.html` | Photo hand-off · approvals inbox · meal review · edit item · plan review |
| `07-train.html` | Plan week · exercise library · template editor · history · session summary |
| `07-progress.html` | Progress overview · exercise chart + PRs · body weight & measurements · energy trend |
| `07-me.html` | Me tab · settings · Claude connection & data access · backup · CSV import · PDF → Claude import |
| `07-setup.html` | Onboarding 1–3 (profile, activity & goal, targets) · Claude setup wizard (overview, deploy relay, add connector) |

Shared patterns: text tabs (`seg`) instead of buttons, hairline lists instead of cards, one accent pill button per screen, a warn dot for pending proposals (also on the Today tab), and timelines for sequences (plan week, wizard steps, connection checks).

- **Look:** airy and sparse. Each screen has one large, light-weight number (Inter 300), thin hairline dividers and **no cards**. Single accent colour: **teal**.
- **Themes:** light and dark are both required, following the system setting by default (F-DS-06). Tokens go in `config/theme.dart`:

  | Token  | Light     | Dark      | Use                              |
  |--------|-----------|-----------|----------------------------------|
  | bg     | `#FBFCFC` | `#121817` | screen background                |
  | text   | `#15201E` | `#E8EFED` | primary text                     |
  | mute   | `#8A9694` | `#76837F` | labels, secondary text           |
  | line   | `#E6EAE9` | `#222B2A` | hairlines, empty tracks          |
  | accent | `#0F9D8A` | `#3DD6C0` | progress, actions, done markers  |
  | soft   | `#E3F4F1` | `#163430` | subtle accent background         |
  | warn   | `#E0684B` | `#FF8A6C` | pending AI proposal, missed      |
  | amber  | `#E3A23B` | `#F0B45A` | over target                      |

- **Overview periods:** a plain-text **Day / Week / Month** switcher (underlined when active) at the top of the overview.
  - **Day:** "kcal left" as the main number, a protein line, then the day as a **timeline** (meals, AI proposals with "Review", the planned workout with "Start", and empty slots with "Add food").
  - **Week:** average kcal as the main number, **one column per day** split by meal, a dashed target line and a dot for each workout day. Summary at the bottom: workouts, average protein, weight change.
  - **Month:** weight change as the main number, then a **heat map with one row per week** (teal = on target, amber = over, pale = under, dot = workout). Each row shows that week's workouts and average kcal. Summary at the bottom: workouts, days on target, average protein.
- **Workout logger:** completed sets as a timeline, the rest timer between sets, the current set with large − / + steppers for kg and reps, and one full-width "Log set" button.
- **Navigation:** 4 text tabs (Today, Train, Food, Me). No icon-heavy chrome.
