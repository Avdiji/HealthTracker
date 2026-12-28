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
├── .github/workflows/release.yml   # tag v*.*.* → lint, test, build APK, GitHub release (§6b)
├── mockups/                        # HTML UI mockups; 07-calm-timeline.html is the locked design (§7)
├── docs/
│   ├── Featurelist.md              # feature catalogue & priorities
│   └── Filestructure.md            # this file
├── tools/
│   ├── branding/make_icon.py       # draws the app icon (Pillow) → health_tracker/assets/branding/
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
    │   └── branding/               # app icon + splash PNGs, generated by tools/branding/make_icon.py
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
│   ├── sessions/                     # logged workouts (sessions + set logs, kcal burned estimated from the sets)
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
│   │   │             progress_usecases.dart   # volume, est. 1RM, PRs, trends (reads SessionRepo; no own data/)
│   │   └── state/    progress_provider.dart
│   │
│   ├── saved_foods/                  # "Saved": what the user chose to keep (one flat list, no foods vs dishes,
│   │   │                             #   no ingredients). Only the user writes it; no MCP tool reads or writes it
│   │   ├── domain/   saved_food_entity.dart, saved_food_repo.dart, saved_food_usecases.dart
│   │   ├── data/     saved_food_repo_impl.dart
│   │   └── state/    saved_food_provider.dart
│   │
│   ├── nutrition/                    # daily log (standalone entries), goals, energy balance (in vs out)
│   │   ├── domain/   macros.dart, food_log_entry_entity.dart, daily_summary_entity.dart, nutrition_goal_entity.dart,
│   │   │             nutrition_repo.dart, nutrition_usecases.dart,
│   │   │             energy_calculator.dart     # BMR (Mifflin-St Jeor), TDEE, goal adjustment, protein g/kg,
│   │   │                                        #   profile-corrected workout kcal (used by sessions/ too)
│   │   ├── data/     nutrition_repo_impl.dart
│   │   └── state/    daily_log_provider.dart, nutrition_goal_provider.dart
│   │
│   ├── food_scan/                    # barcode → Saved → Open Food Facts (no AI, nothing cached)
│   │   ├── domain/   scan_result_entity.dart, food_scan_repo.dart, food_scan_usecases.dart
│   │   ├── data/     food_scan_repo_impl.dart
│   │   └── state/    food_scan_provider.dart
│   │
│   ├── imports/                      # structured file import (JSON / CSV); other files → assistant hand-off
│   │   ├── domain/
│   │   │   ├── import_source_entity.dart     # file meta: name, mime type, size, local copy path
│   │   │   ├── import_kind.dart              # workout routine | workout | workout log | health plan | meal log | body | backup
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
│   │   │   └── proposal_committer.dart       # routes approved payloads to workout/session/food log/saved/body/goal repos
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
│   │   │   │   │   ├── training_tools.dart       # list_exercises, list_workouts, list_sessions
│   │   │   │   │   ├── progress_tools.dart       # get_progress
│   │   │   │   │   ├── nutrition_tools.dart      # get_nutrition_log, get_energy_balance
│   │   │   │   │   ├── body_tools.dart           # get_body_entries
│   │   │   │   │   └── proposal_read_tools.dart  # list_pending_proposals
│   │   │   │   └── propose/
│   │   │   │       ├── training_proposal_tools.dart   # propose_exercises, propose_workout, propose_session_log
│   │   │   │       ├── nutrition_proposal_tools.dart  # propose_meal_log (one entry per dish, totals)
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
│   │       ├── widgets.dart          # exports all of them except assistant_widgets.dart
│   │       ├── layout.dart           # CalmScaffold, TopRow, links, titles, SectionLabel, AsyncView, toast
│   │       ├── lists.dart            # ListRow, Hairlines, Seg, CalmTimeline
│   │       ├── category.dart         # CategoryMark, CategorySplit (look of an exercise category)
│   │       ├── input/                # controls.dart (pills, steppers, switch, fields), actions.dart (DeleteButton, DangerLink,
│   │       │                         #   RowAction, AddRow, SwitchRow, ActionBar, ArrowButton)
│   │       ├── charts/               # charts.dart (line, week, month), mini_charts.dart (SplitBar, CountBars, TrendChart, Sparkline)
│   │       ├── cards/                # display.dart (HeroNumber, MacroBar, StatsRow, Tag, StatusDot, EmptyState)
│   │       ├── dialogs/              # dialogs.dart (confirm, confirmDelete, pickOne, prompts, showCalmSheet)
│   │       └── assistant_widgets.dart # askClaude() hand-off (F-AI-08), AskClaudeLink, AssistantGate, AssistantBadge
│   ├── shell/                        # home_shell.dart: bottom navigation + approvals inbox badge
│   ├── onboarding/                   # onboarding_screen.dart: profile → goal → intake targets (calculator prefill)
│   │                                 #   → optional "connect assistant now or later"
│   ├── dashboard/                    # dashboard_screen.dart: today's timeline, kcal balance, macros, pending approvals
│   ├── exercises/                    # exercise_detail_screen.dart, exercise_editor_screen.dart, exercise_picker_screen.dart,
│   │                                 #   widgets/exercise_library.dart (shared by the Train tab and the picker)
│   ├── workouts/                     # workout_editor_screen.dart
│   ├── train/                        # train_screen.dart: Workouts | Exercises | History (workouts + activities),
│   │                                 #   activity_sheet.dart ("＋ Activity"), widgets/ (workout_views, history_view, training_chart). No plans, no schedule
│   ├── session/                      # active_session_screen.dart (logger, no clock or rest timer), session_summary_screen.dart
│   ├── progress/                     # progress_screen.dart, exercise_progress_screen.dart, body_screen.dart, widgets/
│   ├── nutrition/                    # daily_log_screen.dart, add_food_screen.dart (search Saved), entry_screen.dart
│   │                                 #   (new entry | saved item; "Save for later" switch), goals_screen.dart, widgets/
│   ├── food_scan/                    # barcode_scan_screen.dart, ask_claude_food_screen.dart (text and/or photo → hand-off)
│   ├── saved_foods/                  # saved_list_screen.dart ("Saved": edit/delete without logging, "Log" per row)
│   ├── imports/                      # import_screen.dart (pick/share-in, JSON/CSV preview, or hand-off), widgets/
│   ├── approvals/                    # approvals_inbox_screen.dart, proposal_review_screen.dart,
│   │                                 # widgets/ (per-kind editable previews: workout, session, meal, body, targets)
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
│   │   ├── tables/                   # exercises, workouts, sessions, set_logs, body_entries, saved_foods,
│   │   │                             # food_log, proposals, import_sources,
│   │   │                             # tool_call_log, handoffs, ...
│   │   └── kv_store.dart             # JSON key-value table: profile, settings, targets, assistant config/policy
│   │                                 # (no seed data: the app starts with an empty library)
│   │                                 # (no DAOs: repo impls query Drift directly; schema 2 dropped plans and rest
│   │                                 #  times: onUpgrade rebuilds sessions/workouts/workout_exercises; schema 3
│   │                                 #  dropped foods/dishes/dish_ingredients and food_log.food_id/dish_id, after
│   │                                 #  converting foods and dishes into saved_foods)
│   ├── mcp/                          # transport + protocol (no feature knowledge)
│   │   ├── mcp_server.dart           # JSON-RPC 2.0 dispatch: initialize, tools/list, tools/call, errors
│   │   ├── relay_connection_service.dart  # WebSocket to the relay: auth with device secret, heartbeat, backoff reconnect
│   │   ├── relay_pairing_service.dart     # /pair handshake → device ID + secret + connector URL
│   │   └── models/                   # json_rpc_request_in.dart, json_rpc_response_in.dart, tool_call_in.dart
│   ├── android/
│   │   ├── foreground_service.dart   # keeps the relay connection alive, ongoing notification + quick toggle (F-AI-05)
│   │   ├── notification_service.dart # new-proposal notifications (F-AI-13)
│   │   └── handoff_intent_service.dart    # direct intent to the Claude app (MethodChannel in MainActivity.kt,
│   │                                      #   FileProvider, HTML→text); instruction also on clipboard (F-AI-08)
│   ├── client/
│   │   ├── rest/
│   │   │   └── endpoints.dart
│   │   └── open_food_facts/
│   │       ├── off_client.dart
│   │       ├── off_client_service.dart
│   │       └── models/       off_product_in.dart
│   ├── files/
│   │   └── file_service.dart                 # pick a file (text decoded for JSON/CSV), save via system dialog
│   │                                         # (later: receive files shared into the app)
│   ├── storage/
│   │   └── secure_storage_service.dart       # device secret, connector token (flutter_secure_storage)
│   │                                         # (camera / barcode: image_picker and mobile_scanner used from the screens)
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
├── core/approvals_test.dart          # nothing persisted before approval; unchecked items skipped; no double approve
├── core/tool_registry_test.dart      # MCP dispatch; access policy blocks categories / proposals; calls logged
├── core/proposal_payloads_test.dart  # normalisation (totals → per 100 g) and validation errors
├── core/energy_calculator_test.dart  # Mifflin-St Jeor, goal adjustment, rounding
├── core/session_kcal_test.dart       # workout kcal from sets (not time), timed/distance sets
├── core/import_parsers_test.dart     # Strong-style workout CSV, body CSV (; and decimal commas), routing
├── core/train_overview_test.dart     # sets per category, sparkline series
├── presentation/delete_convention_test.dart  # red bin in rows and top bars, always confirmed
├── presentation/ask_claude_food_test.dart    # text-only hand-off, label needs a photo, instruction text
├── services/backup_test.dart         # export → replace restores; merge adds no duplicates; pre-v2 backups import
├── services/migration_test.dart      # schema v1 → v3 (fixtures/schema_v1.dart): plans and rest columns dropped, foods/dishes → saved_foods
└── helpers/                          # test_container.dart (in-memory Drift database), pump_app.dart (phone-sized widget tests)
```
Planned: widget tests per screen, OFF client with mocked Dio, reconnect logic with a fake WebSocket.

Relay tests live in `tools/mcp_relay/test/`.

---

## 5. Key Packages

| Purpose                     | Package(s)                                                        |
|-----------------------------|-------------------------------------------------------------------|
| State / DI                  | `flutter_riverpod`                                                |
| Local DB                    | `drift`, `drift_flutter`, `build_runner`, `drift_dev` (sqlite3 3.x bundles the native lib; `sqlite3_flutter_libs` is EOL) |
| HTTP (Open Food Facts, pairing) | `dio`                                                         |
| Relay connection            | `web_socket_channel`                                              |
| MCP protocol                | own small JSON-RPC layer (`services/mcp/`)                        |
| Foreground service / notifications | `flutter_foreground_task`, `flutter_local_notifications`   |
| Hand-off / links            | `share_plus`, `url_launcher`                                      |
| Charts                      | own `CustomPainter`s (thin line, week columns, month heat map)    |
| Barcode / camera / gallery  | `mobile_scanner`, `image_picker`                                  |
| Files / CSV                 | `file_picker`, `path_provider`, `csv`                             |
| Payload validation          | `ProposalPayloads.normalize` (hand-written, shared by MCP proposals and file import) |
| Secrets / prefs             | `flutter_secure_storage`; settings live in the Drift `key_values` table |
| Hashing                     | `crypto`                                                          |
| i18n / formatting           | `intl`                                                            |
| Lints                       | `flutter_lints`                                                   |
| Relay (`tools/mcp_relay`)   | TypeScript, `wrangler`, `vitest`, `@cloudflare/workers-types`     |

---

## 6. Conventions

- **File suffixes:** `*_entity.dart`, `*_repo.dart` (interface), `*_repo_impl.dart`, `*_usecases.dart`,
  `*_provider.dart` (Notifier + provider), `*_in.dart` (service DTO), `*_screen.dart`, `*_service.dart`,
  `*_client.dart`, `*_tools.dart` (MCP tool adapters).
- Use `final class` by default and `abstract interface class` for repo/client contracts.
  (Dart 3.13 does not allow `final` on parameters, so parameters are plain.)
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

## 6a. Relay protocol (implemented in `tools/mcp_relay`, see its README)

- `GET /health` → `{"service":"healthtracker-relay"}`. `POST /pair` (optional `X-Pair-Key` = `PAIR_KEY`) →
  `{device_id, device_secret}` with `device_secret = HMAC-SHA256(RELAY_SECRET, device_id)`: the relay stores nothing.
- Phone: WebSocket `/device/<device_id>`, `Authorization: Bearer <device_secret>`. Wrong secret → close code `4401`.
  Heartbeat `{"type":"ping"}` → `{"type":"pong"}` (answered without waking the Durable Object).
- Claude: `POST /mcp/<device_id>.<connector_token>` (Streamable HTTP, JSON responses, stateless; `GET` → 405,
  notifications → 202). Relay → phone `{"type":"mcp","rid","token","message"}`, phone → relay
  `{"type":"mcp_result","rid","message"|null}`. The **phone** checks the connector token (constant time);
  rotating it revokes the old connector URL immediately.
- Phone offline → `tools/call` gets an `isError` result "HealthTracker is offline …", other methods a JSON-RPC error.
- Connection modes: *app open* keeps a 10-minute grace period after leaving the app (foreground service), so
  hand-offs to the Claude app work; *always* keeps the foreground service running. The socket itself runs in the
  main isolate; the foreground service keeps the process alive.
- File import (JSON/CSV) reuses the approvals committer with `source: "import"` after a preview. It is not a proposal.

---

## 6b. CI / Releases (`.github/workflows/release.yml`)

Pushing a tag `vX.Y.Z` runs:

1. **App checks** and **relay checks** in parallel: `dart format --set-exit-if-changed` (all tracked `*.dart` except
   `*.g.dart`), `flutter analyze` (infos fail too), `flutter test`; `tsc --noEmit` + `npm test` in `tools/mcp_relay`.
   Flutter version is read from `health_tracker/.fvmrc`.
2. **Build:** `flutter build apk --release --build-name=X.Y.Z --build-number=<workflow run number>`. The pubspec
   `version` is not used for releases.
3. **Release:** GitHub release for the tag with generated notes, `health-tracker-vX.Y.Z.apk` and its `.sha256`.
   The relay is checked but not deployed.

Cutting a release: `fvm dart format lib test` + `fvm flutter analyze` locally, then `git tag v0.2.0 && git push origin v0.2.0`.

**Signing:** `android/app/build.gradle.kts` signs release builds with `android/key.properties` (git-ignored) when it
exists, else with the debug key. CI writes that file from four repository secrets. Without them the APK is debug-signed
with a throwaway key and **cannot be installed as an update** over a previous release (uninstall wipes local data).
One-time setup: `bash tools/release/setup_signing.sh` (creates `~/.healthtracker/release.jks` + password file and
sets the secrets with `gh`), or by hand:

```
keytool -genkeypair -v -keystore release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias healthtracker
base64 -w0 release.jks      # → secret ANDROID_KEYSTORE_BASE64
```

Secrets: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` (`healthtracker`),
`ANDROID_KEY_PASSWORD`. Keep `release.jks` and its passwords backed up outside the repo: losing them means users
can't update without reinstalling. For local release builds, put the keystore in `android/app/` and create
`android/key.properties` with `storeFile=release.jks`, `storePassword=…`, `keyAlias=…`, `keyPassword=…`.

---

## 7. UI Design (locked: "07 · Calm Timeline")

Reference mockup: [`mockups/07-calm-timeline.html`](../mockups/07-calm-timeline.html). The other mockups in `mockups/` were rejected and are kept for reference only.

Screen mockups in the same style share `mockups/07-kit.css` and `07-kit.js`:

| File | Screens |
|---|---|
| `07-food.html` | Food log · add food (search) · barcode → portion · quick add · dish (pre schema 3: now one entry form and Saved) |
| `07-claude.html` | Photo hand-off · approvals inbox · meal review · edit item · plan review |
| `07-train.html` | Exercise library · workout editor · history · session summary (the plan week is no longer used) |
| `07-progress.html` | Progress overview · exercise chart + PRs · body weight & measurements · energy trend |
| `07-me.html` | Me tab · settings · Claude connection & data access · backup · CSV import · PDF → Claude import |
| `07-setup.html` | Onboarding 1–3 (profile, activity & goal, targets) · Claude setup wizard (overview, deploy relay, add connector) |

Shared patterns: text tabs (`seg`) instead of buttons, hairline lists instead of cards, one accent pill button per screen, a warn dot for pending proposals (also on the Today tab), and timelines for sequences (the day, wizard steps, connection checks).

**Component rules** (use the shared widgets in `presentation/common/widgets/`, don't build one-off versions):

- **Deleting:** always the red bin (`DeleteButton`), never a text link, ✕ or hidden long press. A screen or sheet
  about one item has it at the top right; a list row at its end (`ListRow(onDelete:)`). Every delete of saved data asks
  through `confirmDelete`. Taking something out of an unsaved draft needs no question.
  "Discard" (menu, `danger:`) and "Disconnect" (`DangerLink`) are not deletions and stay red text.
- **Rows:** `RowAction` for a second action on the right (Start, Log), `AddRow` to grow a list, `SwitchRow` for switches.
- **Secondary actions of a screen:** `ActionBar` (round symbols with a label).
- **Exercise categories:** `CategoryMark` and `CategorySplit`; each category has its own colour everywhere (below).

- **Look:** airy and sparse. Each screen has one large, light-weight number (Inter 300), thin hairline dividers and **no cards**. Single accent colour for actions and progress: **teal**. Only the data on the Train tab has more colours.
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

- **Train colours** (`AppColors.legs` …, light / dark): legs blue `#257DE0` / `#338CED`, push pink `#EE7FAC` / `#E24D8B`,
  pull violet `#6A4CE2` / `#9887EF`, core yellow `#F2A600` / `#D28E05`, cardio green `#00B894` / `#00A888`, other = mute.
  Burned energy is orange `#F47230` / `#E76624`, in shades. The order passes the colour-blindness check for neighbours;
  legs/pull and push/cardio are too close on colour alone, so always show names with the colours.

- **Overview periods:** a plain-text **Day / Week / Month** switcher (underlined when active) at the top of the overview.
  - **Day:** "kcal left" as the main number, a protein line, then the day as a **timeline** (meals, AI proposals with "Review", workouts done or running, and empty slots with "Add food").
  - **Week:** average kcal as the main number, **one column per day** split by meal, a dashed target line and a dot for each workout day. Summary at the bottom: workouts done, average protein, weight change.
  - **Month:** weight change as the main number, then a **heat map with one row per week** (teal = on target, amber = over, pale = under, dot = workout). Each row shows that week's workouts and average kcal. Summary at the bottom: workouts, days on target, average protein.
- **Workout logger:** completed sets, the current set with large − / + steppers for kg and reps, and one full-width "Log set" button. No clock and no rest timer.
- **Train tab:** `Workouts | Exercises | History` text tabs, "＋ Activity" top right. Workouts opens with the running or last workout and one big Start/Resume button; the others follow with their exercises, muscle split and when they were last done. Exercises has search, a category filter and groups by category with best set and a small trend line. History is mainly one chart over 12 weeks, ‹ › for older ones, with its own type per metric: **Sets** = a rose with one petal per week (area = sets, split by muscle category, workouts of the week in the middle), **Volume** = one line per category, **Burned** = calendar heat map with a square per day. Tapping a week shows its total and lists only that week's workouts and activities.
- **Progress (Me):** Exercises and Records plot every exercise full width (`TrendPanel`): a curve with amber dots for PRs, and for records the best so far as stairs. Records per month as columns on top.
- **Food tab:** "Saved" top right opens the saved list (edit without logging, "Log" per row). Every log entry stands alone; there is no food vs dish distinction.
- **Navigation:** 4 text tabs (Today, Train, Food, Me). No icon-heavy chrome.
