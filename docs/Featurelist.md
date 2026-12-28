# HealthTracker – Feature List

**Legend**

| Marker  | Meaning                                                                       |
|---------|-------------------------------------------------------------------------------|
| **MVP** | First usable release                                                          |
| **v1.x**| Follow-up release                                                             |
| **Later** | Idea / backlog                                                              |
| 🤖      | Needs a connected AI assistant (**Claude**, using the user's own account, via MCP, see [F-AI](#7-ai-assistant-integration-f-ai)). Hidden or disabled when no assistant is connected |
| ✅ gate | Output is a **proposal** and must be approved by the user before it is saved (see [F-AP](#9-ai-approval-gate-f-ap)) |

Unless a feature has the 🤖 marker, it works fully offline and without AI.

**How AI works in this app:** HealthTracker does not call any AI itself and needs no API keys. The user chats in the
**Claude** app as usual. Claude reaches HealthTracker through an MCP connector to *read* the
user's data and to *propose* changes, and those proposals land in the app's approvals inbox. To start an AI task from
inside HealthTracker, use the **hand-off** (F-AI-08): it sends the photo or file plus an instruction to the
assistant app.

---

## 1. Workouts (F-WO)

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-WO-01  | Custom exercise library | MVP | Create/edit/delete exercises. Fields: name, muscle groups, equipment, tracking type (reps × weight, time, distance, reps only), unit, notes. The app starts empty: no exercises, workouts or foods are pre-installed |
| F-WO-02  | Workouts | MVP | Saved workouts: ordered list of exercises with target sets / reps / weight (or duration / distance for timed and distance exercises). Can be duplicated and reordered. No rest times, no estimated duration |
| F-WO-03  | ~~Fitness plans~~ | Removed | Removed on user request: the app does not schedule workouts. There is no weekly plan, no "planned" or "missed" days on the dashboard. You register workouts and start them when you train |
| F-WO-04  | Active session logger | MVP | Start a saved workout or an empty one. Log each set (prefilled from the last session), add/skip exercises, notes, finish → save. **The app does not track time**: no workout clock, no rest timer, no duration in history |
| F-WO-05  | History | MVP | Train → History: logged workouts (sets, volume, PRs, kcal) and manual activities (F-NU-04), grouped by day. Past sessions can be edited or deleted |
| F-WO-06  | Calories burned per session | MVP | Estimated from the **logged sets**, not from time: each set counts as 2.5 min of work at the strength MET; timed sets count their duration and distance sets ~6 min/km at the cardio MET (never less than one set). Personalized with the profile (weight, height, age, sex) through BMR-corrected METs. Can be overridden manually |
| F-WO-07  | Supersets / circuits, deload weeks, progression rules | Later | e.g. +2.5 kg when all reps are completed |
| F-WO-08  | 🤖 ✅ AI workout generator | v1.x | In Claude: "create an upper-body workout for…". The assistant reads profile, exercise library and workouts, then calls `propose_workout` once per workout (missing exercises are created with it). In the app, "Ask Claude for a workout →" on Train → Workouts is the hand-off (F-AI-08) |
| F-WO-09  | 🤖 AI session feedback | v1.x | Ask the assistant about a session or a period. It reads sessions through read tools and answers in chat. Nothing is saved unless it creates a proposal |

## 2. Progress (F-PR)

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-PR-01  | Per-exercise charts | MVP | Max weight, total volume and estimated 1RM over time |
| F-PR-02  | Personal records | MVP | Detected automatically and highlighted in the session and on charts |
| F-PR-03  | Body weight & measurements | MVP | Log entries and show trend charts (with a moving average) |
| F-PR-04  | Nutrition trends | MVP | kcal in vs out and protein/carbs against goals, per day and week |
| F-PR-05  | Consistency stats | v1.x | Workouts per week, streaks |
| F-PR-06  | Date range filter | MVP | 1W / 1M / 3M / 1Y / all / custom |
| F-PR-07  | 🤖 Progress analysis | v1.x | "How is my bench progressing?" / "Why am I stalling?" The assistant uses `get_progress`, `list_sessions` and nutrition tools and answers in chat. Read-only |

## 3. Nutrition Tracking (F-NU)

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-NU-01  | Daily food log | MVP | Grouped by meal (breakfast, lunch, dinner, snacks). **Every entry stands alone** (schema 3): name, optional grams, total kcal/macros and a note, linked to nothing. There is no food vs dish distinction; eating the same thing twice gives two independent entries. Entries come from the entry form, Saved, barcode scans or assistant proposals. The meal sheet can change grams, move, "Save for later" or delete an entry |
| F-NU-02  | Macro totals | MVP | Calories, protein and carbs, plus fat (optional), per meal and per day |
| F-NU-03  | Intake targets | MVP | The user is **asked** for a daily calorie and protein target (carbs optional) during onboarding, and can change it any time in settings. Fields are prefilled from the calculator (F-NU-09) as an editable default. With an assistant connected, "Ask assistant" (🤖 ✅) leads to `propose_intake_targets`, and the suggestion replaces the prefill once the user accepts or edits it |
| F-NU-04  | Energy out | MVP | BMR (from height, age, weight, sex) plus everyday activity (activity level) plus logged workout kcal (F-WO-06) plus manual activity entries. Activities are added on the **Train** tab ("＋ Activity", any past day) and listed in Train → History. Recalculated whenever the profile or weight changes |
| F-NU-05  | Energy balance view | MVP | In vs out per day, with remaining macros shown as rings or bars |
| F-NU-06  | New entry | MVP | One form for everything: name, amount in g (optional), kcal, protein, carbs, fat, note. When the values are known per gram (barcode, Saved item with grams), changing the amount scales them. A **"Save for later"** switch (off by default) also keeps a copy in Saved |
| F-NU-07  | Copy meal / previous day | v1.x | |
| F-NU-08  | Saved | MVP | One flat list of what the **user** chose to keep: name, portion grams (optional), totals for that portion, note, barcode, favorite. Only the user's "Save for later" switch (entry form, review screen, meal sheet) or "＋ New" in Saved puts things there; Claude can neither read nor write it. **Saved** (Food tab, top right) edits/deletes items and "Log" adds a new entry to today. Add food searches Saved. Logging copies the values, so editing or deleting a saved item never changes logged entries. Schema 3 converted old foods (one portion: first serving or 100 g) and dishes (one serving, ingredients as note) into saved items |
| F-NU-09  | Energy calculator | MVP | BMR with the Mifflin-St Jeor formula, TDEE = BMR × activity factor, and a goal adjustment (cut / maintain / bulk, plus a rate in kg per week). Protein default in g per kg of body weight. Used for F-NU-04 and as the default for F-NU-03 |
| F-NU-10  | Weight-driven updates | v1.x | When a new body weight is logged (F-PR-03), BMR and the burn estimates update. The app offers (never forces) adjusted intake targets |

## 4. Food Scanning (F-FS)

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-FS-01  | Barcode scan | MVP | Scan, then look up in the local DB, then Open Food Facts. Pick a portion and log it. The product is cached as a food. Works without AI |
| F-FS-02  | Manual fallback | MVP | If the product is not found, create the food from the scanned barcode by hand |
| F-FS-03  | 🤖 ✅ Photo macro estimate | MVP (when connected) | Send a meal photo to Claude ("log this as lunch"), directly or through the in-app hand-off from the camera screen. The assistant estimates **one dish per dish or drink** (never per ingredient) with total macros and the ingredients as a text note, and calls `propose_meal_log`. The user reviews and edits, then approves; each dish becomes its own entry. Per dish, the user may switch on "Save for later" |
| F-FS-04  | 🤖 ✅ Nutrition label | v1.x | Photo of a nutrition label sent to the assistant leads to `propose_meal_log` with one serving as one dish |
| F-FS-05  | Keep scan photo | v1.x | For hand-offs started in the app, the photo stays on the phone and is attached to the approved log entry |
| F-FS-06  | 🤖 ✅ Describe a dish | MVP (when connected) | Add food → "Ask Claude": describe what you ate in words, add a photo, or both. Text alone is enough; only a nutrition label needs its photo. Same result as F-FS-03: `propose_meal_log`, reviewed before anything is logged |

## 5. Dishes (F-DI) – removed in schema 3

There is no dish builder or food library any more. Everything eaten is a standalone entry (F-NU-01); things worth
repeating live in Saved (F-NU-08). F-DI-01 … F-DI-04 (`propose_dish`, `search_foods`, `list_dishes`) are gone.

## 6. File Import (F-IM)

Bring external files into the app: workout routines, health/nutrition plans, tracked workouts, meal logs and more.

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-IM-01  | Pick files | MVP | Pick any file. Structured files (app JSON, CSV) are imported directly. Everything else (PDF, HTML, images, text) goes to the assistant hand-off (F-IM-06) |
| F-IM-02  | Share into app | v1.x | Receive files from the Android share sheet (e.g. a PDF from a coach or an email attachment) |
| F-IM-03  | Non-AI import | MVP | App JSON export format and CSV (workout logs, foods, body entries) with a column-mapping step. The result is shown as a preview before saving |
| F-IM-04  | Kind selection | MVP | Workout routine · workout · tracked workout log · health/nutrition plan · meal log · body measurements · own backup. Detected for JSON/CSV and chosen by the user for hand-offs (it becomes part of the instruction) |
| F-IM-05  | Import via the assistant | MVP | Share a PDF/HTML/image straight to Claude ("import this into HealthTracker"). The assistant reads it and calls the matching `propose_*` tools. Unknown exercises are matched through read tools or proposed as new; food goes in as eaten dishes |
| F-IM-06  | 🤖 ✅ In-app hand-off | MVP (when connected) | From the import screen, "Send to Claude" shares the file with the assistant plus an instruction that includes the kind and a hand-off ID. The resulting proposal is linked back to the original file. Train → "Import a routine →" does the same for a workout routine (HTML, PDF, photo): Claude reuses matching exercises, creates the rest and proposes one workout per training day (no schedule) |
| F-IM-07  | Keep original | v1.x | The original file is stored locally and linked from the created records ("imported from …") |
| F-IM-08  | Duplicate detection | v1.x | Warns if a session with the same date and content already exists |

## 7. AI Assistant Integration (F-AI)

Bring your own **Claude** account (Free, Pro or Max). Claude is the only supported assistant. No API keys, no AI costs inside the app, no cloud storage.

```
Claude app ─► Anthropic cloud ─► Cloudflare Worker relay (user's own account, stores nothing)
                                                        ▲
                                                        │ outgoing WebSocket (no VPN, no port forwarding)
                                                        │
                                            HealthTracker on Android (MCP server + local DB)
```

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-AI-01  | Optional, off by default | MVP | The app is fully usable without an assistant. 🤖 UI is hidden or shows "Connect an assistant" while not connected |
| F-AI-02  | Claude custom connector | MVP | HealthTracker is added as a **custom connector** (remote MCP) in Claude. Available on Free (limited to one custom connector), Pro and Max. Added once on claude.ai and then usable in the Claude Android app. Plan details are shown in the setup guide (F-AI-07) and may change on Anthropic's side |
| F-AI-03  | On-device MCP server | MVP | HealthTracker implements an MCP server (JSON-RPC: `initialize`, `tools/list`, `tools/call`) that runs in the app. It exposes **read tools** and **proposal tools** (see the tool table below). Server instructions explain the app's data model and the approval rule to the assistant |
| F-AI-04  | Cloudflare relay | MVP | A small Worker deployed to the **user's own** free Cloudflare account (source in `tools/mcp_relay/`). It gives the assistant a public HTTPS MCP endpoint and forwards each request over the phone's open WebSocket. **Stateless:** no database, no logs of payloads, nothing stored. If the phone is not connected, it returns a clear "HealthTracker is offline — open the app or enable 'Connect to assistant'" tool error |
| F-AI-05  | Connection service | MVP | Android foreground service with an ongoing notification ("Connected to Claude"). Can be toggled in settings and from the notification. Reconnects automatically with backoff on network changes. Modes: *only while app is open* / *always (background)*. Battery-optimization exemption is explained, not forced |
| F-AI-06  | Pairing & authentication | MVP | **Phone ↔ relay:** device secret created at pairing, kept in secure storage. **Assistant ↔ relay:** an unguessable connector URL with a token for the MVP. v1.x: OAuth served by the relay, approved with a prompt on the phone ("Allow Claude to access HealthTracker?"). Secrets can be rotated or revoked any time, which immediately disconnects the old connector |
| F-AI-07  | Setup guide (in-app wizard) | MVP | Step by step: ① what you need (Claude account, free Cloudflare account) ② deploy the relay (copy-paste commands, or the "Deploy to Cloudflare" button from F-AI-12) ③ enter the relay URL and pair ④ copy the connector URL ⑤ add it as a custom connector in Claude (deep link to claude.ai connector settings, with screenshots) ⑥ enable the connector in a chat ⑦ test: ask "Check my HealthTracker connection" → `ping`, and the app shows ✅. Includes troubleshooting (offline, wrong URL, connector limit reached on Free, battery optimization) and links to Anthropic's current help pages |
| F-AI-08  | Hand-off to assistant | MVP | "Ask Claude" buttons in add food (text and/or photo), import, workout generator and intake targets. They send a direct intent to the Claude app in a fresh task (native channel + FileProvider; never the share sheet, errors are shown instead; HTML is converted to plain text when Claude doesn't accept it) with the photo or file plus a prefilled instruction that includes a hand-off ID. If Claude doesn't accept prefilled text, the instruction is copied to the clipboard. Results come back automatically as proposals, with no copy-pasting back |
| F-AI-09  | Data access controls | MVP | Per-category toggles for what the assistant may read (profile, training, nutrition, body, progress). Disabled categories return "not shared" from the read tools. Proposal tools can be turned off entirely |
| F-AI-10  | Activity log | v1.x | Local log of every tool call (time, assistant, tool, read/proposal, size), with "clear log" |
| F-AI-11  | Status & privacy notice | MVP | Settings show connection status, and the last tool call. Before the first connect, the app explains what is sent where: data requested by the assistant passes through the relay to Anthropic and is processed under its terms. Nothing is stored on the relay |
| F-AI-12  | One-click relay deploy | v1.x | "Deploy to Cloudflare" button in the repo README and in the wizard, so no terminal is needed |
| F-AI-13  | New-proposal notification | MVP | When the assistant creates a proposal, a notification ("Claude proposed: Lunch – 640 kcal") opens the review screen |

### MCP tools

| Tool | Type | Purpose |
|------|------|---------|
| `ping` | system | Connection test, returns app version and the shared categories |
| `get_profile`, `get_intake_targets` | read | Profile (age, sex, height, weight, activity, goal) and current targets |
| `list_exercises`, `list_workouts` | read | Training setup |
| `list_sessions` (date range) | read | Logged workouts with sets |
| `get_progress` (exercise, metric, range) | read | Max weight / volume / est. 1RM series, PRs |
| `get_nutrition_log` (date range), `get_energy_balance` | read | Food log, totals, kcal in vs out |
| `get_body_entries` | read | Weight and measurements |
| `list_pending_proposals` | read | Avoid duplicate proposals |
| `propose_exercises`, `propose_workout` | proposal | Training changes (one `propose_workout` per workout) |
| `propose_session_log` | proposal | Tracked workouts (e.g. from an imported file) |
| `propose_meal_log` | proposal | Nutrition: one entry per dish with totals, ingredients as text. There are no food or dish tools |
| `propose_body_entry`, `propose_intake_targets` | proposal | Body and targets |

Every `propose_*` tool validates its payload against a JSON schema, creates a **pending proposal only**, and returns
"Sent to HealthTracker for approval" to the assistant. No tool writes user data directly.

## 8. Data & Settings (F-DS)

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-DS-01  | Local-only storage | MVP | Drift/SQLite on the device. No account, no cloud storage |
| F-DS-02  | JSON export | MVP | Full backup (schema-versioned) shared through the share sheet or saved to a file. Pairing secrets and the relay token are excluded |
| F-DS-03  | JSON import | MVP | Restore a backup with **replace** or **merge**. Validates the schema version and migrates if needed |
| F-DS-04  | Onboarding & profile | MVP | Age (birth date), sex, height, weight, activity level, goal (cut / maintain / bulk, target weight, rate). Then calorie and protein targets (F-NU-03), prefilled by the calculator. Optional step: "Connect Claude now or later" (F-AI-07). Everything can be edited later in the profile |
| F-DS-05  | Units | MVP | kg/lb, kcal/kJ, cm/in |
| F-DS-06  | Theme | MVP | Light, dark or system |
| F-DS-07  | CSV export | Later | Sessions, food log, body entries |

## 9. AI Approval Gate (F-AP)

**Rule: nothing generated or extracted by AI is saved to the user's data until the user approves it.**

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-AP-01  | Proposals | MVP | Every `propose_*` tool call becomes a `Proposal`: payload, origin (Claude, tool), optional hand-off ID and source file/photo, timestamp, status |
| F-AP-02  | Review screen | MVP | Editable, typed preview per kind (workout, session, meal, body entry, targets). The user can edit any field, remove items and fix exercise matches. Meal dishes have a per-dish "Save for later" switch that only the user can set |
| F-AP-03  | Approve / reject | MVP | **Approve** saves the edited payload in one transaction. **Reject** discards it. Partial approval is possible (e.g. approve 3 of 4 imported sessions) |
| F-AP-04  | Approvals inbox | MVP | Pending proposals survive app restarts. A badge appears in the navigation and on the dashboard, plus a notification (F-AI-13) |
| F-AP-05  | AI provenance | v1.x | Approved records keep an "added by Claude" marker and a link to the source |
| F-AP-06  | No silent writes | MVP | Enforced architecturally: MCP tools can only read or create proposals, and only `ApproveProposalUseCase` writes. Covered by tests |

## 10. Later / Ideas

- Health Connect import of steps and burned kcal
- Reminders (workout days, meal logging), home-screen widgets
- Localization (EN / DE)
- Wear OS companion

## 11. Non-Functional Requirements

- **Platform:** Android only. Flutter pinned with **fvm**.
- **Architecture:** MVVM-ish with Riverpod. See [Filestructure.md](Filestructure.md).
- **Offline-first:** everything except Open Food Facts lookups and assistant access works offline.
- **Privacy:** user data is stored only on the phone. It leaves the device only through Open Food Facts barcode lookups, assistant tool calls the user enabled (through their own stateless relay to Anthropic), or an export the user starts.
- **Security:** pairing secrets live in Android secure storage and are never logged or exported. The relay authenticates both sides. The connector can be revoked instantly.
- **Testing:** unit tests for use cases and repos (in-memory DB), MCP tool tests (schema validation, proposal-only), widget tests for main screens, and relay tests in `tools/mcp_relay/`.
