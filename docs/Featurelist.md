# FitRep – Feature List

**Legend**

| Marker  | Meaning                                                                       |
|---------|-------------------------------------------------------------------------------|
| **MVP** | First usable release                                                          |
| **v1.x**| Follow-up release                                                             |
| **Later** | Idea / backlog                                                              |
| 🤖      | Needs an AI set up by the user (**Claude, ChatGPT, Mistral or Ollama**, with their own API key, see [F-AI](#7-ai-assistant-f-ai)). Hidden, or leads to the setup, while AI is off |
| ✅ gate | Output is a **proposal** and must be approved by the user before it is saved (see [F-AP](#9-ai-approval-gate-f-ap)) |

Unless a feature has the 🤖 marker, it works fully offline and without AI.

**How AI works in this app:** the user picks a provider and enters their own API key. The app then talks to that provider
directly and shows the result; nothing leads to another app. The AI can *read* the data the user shares and *propose*
new entries, changes and deletions, and those proposals wait in the app for approval.

---

## 1. Workouts (F-WO)

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-WO-01  | Custom exercise library | MVP | Create/edit/delete exercises. Fields: name, muscle groups, equipment, tracking type (reps × weight, time, distance, reps only), unit, notes. The app starts empty: no exercises, workouts or foods are pre-installed |
| F-WO-02  | Workouts | MVP | Saved workouts: ordered list of exercises with target sets / reps / weight (or duration / distance for timed and distance exercises). Can be duplicated and reordered. No rest times, no estimated duration |
| F-WO-03  | ~~Fitness plans~~ | Removed | Removed on user request. Replaced by an optional plan per workout (F-WO-10) |
| F-WO-04  | Active session logger | MVP | Start a saved workout or an empty one. Log each set (prefilled from the last session, or from the workout's targets when they changed since it was last done; then "New target" is shown), add/skip exercises, notes, finish → save. **The app does not track time**: no workout clock, no rest timer, no duration in history |
| F-WO-05  | History | MVP | Train → History: logged workouts (sets, volume, PRs, kcal), newest first. Past sessions can be added, edited (F-WO-15) or deleted |
| F-WO-06  | Calories burned per session | MVP | Estimated from the **logged sets**, not from time: each set counts as 2.5 min of work at the strength MET; timed sets count their duration and distance sets ~6 min/km at the cardio MET (never less than one set). Personalized with the profile (weight, height, age, sex) through BMR-corrected METs. Can be overridden manually |
| F-WO-07  | Supersets / circuits, deload weeks, progression rules | Later | e.g. +2.5 kg when all reps are completed |
| F-WO-08  | 🤖 ✅ AI workout generator | v1.x | "Ask AI" on Train → Workouts: describe the workout. The AI reads profile, exercise library and workouts, then calls `propose_workout` once per workout (missing exercises are created with it) |
| F-WO-09  | 🤖 AI session feedback | v1.x | Ask about a session or a period in "Ask AI" (F-AI-12). Nothing is saved unless it creates a proposal |
| F-WO-10  | Planned workouts | MVP | Every workout can have a plan, set in its editor (row "Plan", off by default): **weekdays** (Mon – Sun), an **interval** (every N days from a first day) or the **order** (F-WO-11). On its day, the Overview proposes it with Start, Move and Skip; Train → Workouts puts it first (due today, then missed, then the next coming up; the last workout only without any plans) and marks others "Today" or "Missed". There is no planning section and no calendar. It stays a proposal: any other workout can be started. Finishing the workout settles it, also later than planned |
| F-WO-11  | Order | MVP | One repeating list of workouts and rest days, one entry per day (push → pull → legs → rest), shared by the workouts in it. It waits at a workout until that is done, skipped or moved, so the sequence never changes. Done late or moved: everything after it shifts along. Any entry can be made the next one |
| F-WO-12  | Missed workouts | MVP | The morning after (9:00) a notification tells about it, also with the app closed and after a restart, and the Overview asks: **Skip** (everything else keeps its day) or **Move** to another day (weekdays and intervals: only this one). Of a weekday or interval plan only the latest one counts as missed |
| F-WO-13  | 🤖 ✅ Plans by AI | MVP | `list_workouts` shows plans, missed and coming workouts. `propose_workout_plan` creates, changes or removes plans; workouts that still wait for approval can be planned by name |
| F-WO-14  | 🤖 ✅ Training check | MVP | The AI goes through **every** exercise with enough data (the app names them in the request) and proposes a change for each one that needs it: a small step up when all targets were reached repeatedly, lowering or swapping an exercise when it stalls, or a new exercise or workout when the data clearly shows that something is missing. Age, goal, body weight trend, energy balance and protein are weighed in as far as they are shared: smaller steps while losing weight or eating too little, and food named as the likely cause of a stall. So is the plan (F-WO-10, F-WO-11): training frequency, rest days and missed workouts; the plan itself is never changed by a check. Food is judged by weekly averages, so single cheat days don't lead to a change. Targets that were not trained with yet are left alone. The **calorie and protein targets** are re-evaluated in the same check (`propose_intake_targets`), from the real weight trend against the goal, food, training load and progress: small steps, at the earliest 14 days after the last change and only with enough weigh-ins and logged days. If nothing needs to change, nothing is proposed, and the app refuses proposals that change no exercise or target. Changes come as `propose_edit` (with a rationale shown in the review) or `propose_workout`. Enough data means at least 3 logged workouts with the exercise; the app checks that itself, before anything is sent. **By button**: Today → "Check progress", below "Ask AI". **Automatically**: after a finished workout while the app is open, switched on in Me → AI assistant (off by default, it uses the API key), at most every 7 days (a check by button counts too) and not while a training or intake target proposal waits. Results wait in the approvals inbox; failures only show in the AI activity log and the next workout tries again |
| F-WO-15  | Log editor (past workouts) | MVP | "Log workout" in the timeline of every day in the Overview, next to the meals, and only there: pick a saved workout or an empty one, prefilled from the last session or the targets, then fill in everything on one page and save. "Edit" on a logged workout opens the same page: add exercises, correct sets, move it to another day. Works next to a running workout. kcal come from the sets unless entered by hand, records are flagged again in date order, a missed workout logged on its day is settled, and the automatic training check does not run |
| F-WO-16  | Single exercises | MVP | "Log exercise" in the timeline of every day in the Overview: pick or create an exercise, last time's sets are filled in, save. Stored as a logged workout without a name or template and shown under the exercise's name, so it counts for records, progress, muscle balance, kcal and history. Also for runs and rides (time or distance exercises). Replaces the manual activities, which were removed on user request |

## 2. Progress (F-PR)

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-PR-01  | Per-exercise charts | MVP | Max weight, total volume and most reps in a set over time |
| F-PR-02  | Personal records | MVP | Detected automatically and highlighted in the session and on charts |
| F-PR-03  | Body weight & measurements | MVP | Log entries and show trend charts (with a moving average) |
| F-PR-04  | Nutrition trends | MVP | kcal in vs out and protein/carbs against goals, per day and week |
| F-PR-05  | Consistency stats | v1.x | Workouts per week, streaks |
| F-PR-06  | Date range filter | MVP | 1W / 1M / 3M / 1Y / all / custom |
| F-PR-07  | 🤖 Progress analysis | v1.x | "How is my bench progressing?" / "Why am I stalling?" in "Ask AI" (F-AI-12). The AI uses `get_progress`, `list_sessions` and the nutrition tools. Read-only |
| F-PR-08  | Exercise statistics | MVP | Per exercise. All-time records with their workout: best set, max reps, best volume in one workout (most reps, time or distance without weights), and the heaviest weight for at least 1, 3, 5, 8, 10 and 12 reps. Totals in the chosen range: workouts, workouts per week, last time, sets, reps, volume. No estimated 1RM (removed on user request) |

## 3. Nutrition Tracking (F-NU)

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-NU-01  | Daily food log | MVP | Grouped by meal (breakfast, lunch, dinner, snacks). **Every entry stands alone** (schema 3): name, optional grams, total kcal/macros and a note, linked to nothing. There is no food vs dish distinction; eating the same thing twice gives two independent entries. Entries come from the entry form, Saved, barcode scans or assistant proposals. The meal sheet can change grams, move, "Save for later" or delete an entry |
| F-NU-02  | Macro totals | MVP | Calories, protein and carbs, plus fat (optional), per meal and per day |
| F-NU-03  | Intake targets | MVP | The user is **asked** for a daily calorie and protein target (carbs optional) during onboarding, and can change it any time in settings. Fields are prefilled from the calculator (F-NU-09) as an editable default. With AI set up, "Ask AI" (🤖 ✅) leads to `propose_intake_targets`, and the suggestion replaces the prefill once the user accepts or edits it |
| F-NU-04  | Energy out | MVP | BMR (from height, age, weight, sex) plus everyday activity (activity level) plus logged workout kcal (F-WO-06), single exercises included. Recalculated whenever the profile or weight changes |
| F-NU-05  | Energy balance view | MVP | In vs out per day, with remaining macros shown as rings or bars |
| F-NU-06  | New entry | MVP | One form for everything: name, amount in g (optional), kcal, protein, carbs, fat, note. When the values are known per gram (barcode, Saved item with grams), changing the amount scales them. A **"Save for later"** switch (off by default) also keeps a copy in Saved |
| F-NU-07  | Copy meal / previous day | v1.x | |
| F-NU-08  | Saved | MVP | One flat list of what the **user** chose to keep: name, portion grams (optional), totals for that portion, note, barcode, favorite. Only the user's "Save for later" switch (entry form, review screen, meal sheet) or "＋ New" in Saved puts things there; the AI can neither read nor write it. **Saved** (Food tab, top right) edits/deletes items and It never logs anything; that happens through "Add food" in the Overview. Add food searches Saved. Logging copies the values, so editing or deleting a saved item never changes logged entries. Schema 3 converted old foods (one portion: first serving or 100 g) and dishes (one serving, ingredients as note) into saved items |
| F-NU-09  | Energy calculator | MVP | BMR with the Mifflin-St Jeor formula, TDEE = BMR × activity factor, and a goal adjustment (cut / maintain / bulk, plus a rate in kg per week). Protein default in g per kg of body weight. Used for F-NU-04 and as the default for F-NU-03 |
| F-NU-11  | Food statistics | MVP | The Food tab: energy, protein, carbs (and fat when shown) for 1 week, 1 month, 3 months or 1 year. Average per logged day, one tappable bar per day (per week for 3 months, per month for 1 year) with the target line, days on target, lowest and highest day, average by meal and the foods that add the most. **Food and workouts are only logged in the Overview**, on any past day |
| F-NU-10  | Weight-driven updates | v1.x | When a new body weight is logged (F-PR-03), BMR and the burn estimates update. The app offers (never forces) adjusted intake targets |

## 4. Food Scanning (F-FS)

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-FS-01  | Barcode scan | MVP | Scan, then look up in the local DB, then Open Food Facts. Pick a portion and log it. The product is cached as a food. Works without AI |
| F-FS-02  | Manual fallback | MVP | If the product is not found, create the food from the scanned barcode by hand |
| F-FS-03  | 🤖 ✅ Photo macro estimate | MVP | Add food → "Ask AI" with a meal photo. The AI estimates **one dish per dish or drink** (never per ingredient) with total macros and the ingredients as a text note, and calls `propose_meal_log`. The review opens right away; the user edits and approves, and each dish becomes its own entry. Per dish, the user may switch on "Save for later" |
| F-FS-04  | 🤖 ✅ Nutrition label | v1.x | Photo of a nutrition label leads to `propose_meal_log` with one serving as one dish |
| F-FS-05  | Keep scan photo | v1.x | The photo stays on the phone and is attached to the approved log entry |
| F-FS-06  | 🤖 ✅ Describe a dish | MVP | Add food → "Ask AI": describe what you ate in words, add a photo, or both. Text alone is enough; only a nutrition label needs its photo. Same result as F-FS-03: `propose_meal_log`, reviewed before anything is logged |

## 5. Dishes (F-DI) – removed in schema 3

There is no dish builder or food library any more. Everything eaten is a standalone entry (F-NU-01); things worth
repeating live in Saved (F-NU-08). F-DI-01 … F-DI-04 (`propose_dish`, `search_foods`, `list_dishes`) are gone.

## 6. File Import (F-IM)

Bring external files into the app: workout routines, health/nutrition plans, tracked workouts, meal logs and more.

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-IM-01  | Pick files | MVP | Pick any file. Structured files (app JSON, CSV) are imported directly. Everything else (PDF, HTML, images, text) is read by the AI (F-IM-06) |
| F-IM-02  | Share into app | v1.x | Receive files from the Android share sheet (e.g. a PDF from a coach or an email attachment) |
| F-IM-03  | Non-AI import | MVP | App JSON export format and CSV (workout logs, foods, body entries) with a column-mapping step. The result is shown as a preview before saving |
| F-IM-04  | Kind selection | MVP | Workout routine · workout · tracked workout log · health/nutrition plan · meal log · body measurements · own backup. Detected for JSON/CSV and chosen by the user for files the AI reads (it becomes part of the instruction) |
| F-IM-05  | ~~Import via the Claude app~~ | Removed | Replaced by F-IM-06: files are read inside the app |
| F-IM-06  | 🤖 ✅ Read files with AI | MVP | PDF, photo, HTML and text files go to the AI together with the chosen kind. HTML and text are sent as plain text, PDFs and photos as they are (Ollama can't read PDFs). Unknown exercises are matched through read tools or proposed as new; food goes in as eaten dishes. |
| F-IM-07  | Keep original | v1.x | The original file is stored locally and linked from the created records ("imported from …") |
| F-IM-08  | Duplicate detection | v1.x | Warns if a session with the same date and content already exists |

## 7. AI Assistant (F-AI)

Bring your own API key. The app calls the provider itself: no redirects, no server in between, no account with us.

```
FitRep on Android ──HTTPS──► api.anthropic.com | api.openai.com | api.mistral.ai | Ollama (own server or ollama.com)
   runs the tools locally ◄── tool calls ──
```

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-AI-01  | Optional, off by default | MVP | The app is fully usable without AI. 🤖 UI is hidden or leads to the setup while AI is off |
| F-AI-02  | Choose a provider | MVP | Claude, ChatGPT (OpenAI), Mistral or Ollama. Asked in the last onboarding step ("No AI" is the default) and in Me → AI assistant. Switching is one tap: every provider keeps its key and model until it is removed |
| F-AI-03  | Tools on the phone | MVP | The app gives the model **read tools** and **proposal tools** (table below), runs them locally and returns the results until there is an answer, at most 16 rounds per request. The system prompt explains the data model and the approval rule |
| F-AI-04  | ~~Cloudflare relay~~ | Removed | No relay, no MCP endpoint for outside apps |
| F-AI-05  | ~~Connection service~~ | Removed | No background service |
| F-AI-06  | API keys | MVP | One key per provider in Android secure storage, never logged, exported or shown again. "Test & connect" sends one tiny request; only a key that works is stored. Ollama needs a server address (own server: no key; ollama.com: key) |
| F-AI-07  | ~~Connector setup wizard~~ | Removed | Replaced by the short setup form (F-AI-02) with a "Create a key" link per provider |
| F-AI-08  | "Ask AI" buttons | MVP | In add food (text and/or photo), import, workouts, the training check (F-WO-14) and intake targets. The request runs in the app; when it leads to exactly one proposal, its review opens right away. Failed requests can be repeated |
| F-AI-09  | Data access controls | MVP | Per-category toggles for what the AI may read (profile, training, nutrition, body, progress). Disabled categories return "not shared", and their records can't be proposed for change or deletion. Proposals can be turned off entirely |
| F-AI-10  | Activity log | v1.x | Local log of every request (model, tokens used) and tool call (time, tool, read/proposal, size), with "clear log" |
| F-AI-11  | Privacy notice | MVP | The setup says what is sent where, that API use is paid separately from a Claude or ChatGPT subscription, and that plain http to an own Ollama server is not encrypted |
| F-AI-12  | "Ask AI" screen | MVP | Free question or change request with an optional photo or file (PDF, HTML, CSV, text; an unreadable file is refused when picked), from Me and the Overview. Follow-up questions work while the screen is open; the conversation is not stored. Proposals appear below the answer with "Review" |
| F-AI-13  | New-proposal notification | MVP | When a proposal arrives while the app is in the background, a notification opens its review |
| F-AI-14  | Model choice | MVP | A sensible default model per provider (Ollama: the first installed model that can use tools, preferably with vision). Can be changed in Me → AI assistant from the provider's own list |
| F-AI-15  | 🤖 Dictation | MVP | A microphone in every field whose text goes to the AI: Ask AI (incl. follow-up questions), Ask AI for food (dish, label note) and the workout request. Uses the phone's speech recognition, in the app's language with the phone's region (`de-AT`). The words go behind the text that is there and are never sent by themselves. A tap listens until a pause or a second tap; holding the microphone listens through pauses until it is released; typing, sending or leaving ends it. Asks for the microphone at first use. The AI setup says that the phone may send the speech to its provider |

### Tools

| Tool | Type | Purpose |
|------|------|---------|
| `get_profile`, `get_intake_targets` | read | Profile (age, sex, height, weight, activity, goal) and current targets |
| `list_exercises`, `list_workouts` | read | Training setup, plans and the next planned workouts |
| `list_sessions` (date range) | read | Logged workouts with sets |
| `get_progress` (exercise, metric, range) | read | Max weight / volume / reps series, all-time records, totals in the range, PRs |
| `get_nutrition_log` (date range), `get_energy_balance` | read | Food log, totals, kcal in vs out |
| `get_body_entries` | read | Weight and measurements |
| `list_pending_proposals` | read | Avoid duplicate proposals |
| `propose_exercises`, `propose_workout` | proposal | Training changes (one `propose_workout` per workout) |
| `propose_workout_plan` | proposal | When workouts are planned: weekdays, interval, the order, or none |
| `propose_session_log` | proposal | Workouts or single exercises the user already did, described or from an imported file |
| `propose_meal_log` | proposal | Nutrition: one entry per dish with totals, ingredients as text. There are no food or dish tools |
| `propose_body_entry`, `propose_intake_targets` | proposal | Body and targets |
| `propose_edit` | proposal | Change existing food entries, workouts, exercises, logged workouts or body entries, with an optional rationale |
| `propose_delete` | proposal | Delete such records |

Every `propose_*` tool validates its payload against a JSON schema, creates a **pending proposal only**, and returns
that it waits for approval. No tool writes user data directly. The Saved list is off-limits for every tool.

## 8. Data & Settings (F-DS)

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-DS-01  | Local-only storage | MVP | Drift/SQLite on the device. No account, no cloud storage. Android's automatic Google backup is off, so uninstalling deletes everything; a direct transfer to a new phone (Android 12+) takes the database, never the API keys |
| F-DS-02  | JSON export | MVP | Full backup (schema-versioned) shared through the share sheet or saved to a file. API keys are excluded |
| F-DS-03  | JSON import | MVP | Restore a backup with **replace** or **merge**. Validates the schema version and migrates if needed |
| F-DS-04  | Onboarding & profile | MVP | First the language (F-DS-08), then age (birth date), sex, height, weight, activity level, goal (cut / maintain / bulk, target weight, rate). Then calorie and protein targets (F-NU-03), prefilled by the calculator. Last step: which AI to use, if any (F-AI-02). Everything can be edited later in the profile |
| F-DS-05  | Units | MVP | kg/lb, kcal/kJ, cm/in |
| F-DS-06  | Theme | MVP | Light, dark or system |
| F-DS-07  | CSV export | Later | Sessions, food log, body entries |
| F-DS-08  | Languages | MVP | English, German, French, Spanish and Italian. The first onboarding step asks for the language, preselected from the phone; without a choice the app follows the phone (English when it has neither). Changed any time in Me → Settings (Auto or one of the languages), at once and without a restart. Covers all texts, plurals, dates, numbers, errors, notifications, proposals and the language the AI answers in. What the user typed is never translated |

## 9. AI Approval Gate (F-AP)

**Rule: nothing generated or extracted by AI is saved to the user's data until the user approves it.**

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-AP-01  | Proposals | MVP | Every `propose_*` tool call becomes a `Proposal`: payload, origin (tool), source file/photo, timestamp, status |
| F-AP-02  | Review screen | MVP | Editable, typed preview per kind (workout, session, meal, body entry, targets). Every value that would be saved can be changed: names, days and times, notes, amounts and macros, and for workouts every exercise (swap, add, remove, reorder) with its sets, reps and weights. Edits only touch the copy under review; leaving asks before they are lost. An edit of a record offers all its fields, and a value set back to what it was is no longer a change. Changes show the old and new value of every field, deletions show what goes with them (e.g. an exercise's logged sets); records can be left out one by one, and a deletion is confirmed once more. Meal dishes have a per-dish "Save for later" switch that only the user can set |
| F-AP-03  | Approve / reject | MVP | **Approve** saves the edited payload in one transaction. **Reject** discards it. Partial approval is possible (e.g. approve 3 of 4 imported sessions) |
| F-AP-04  | Approvals inbox | MVP | Pending proposals survive app restarts. A badge appears in the navigation and on the dashboard, plus a notification (F-AI-13) |
| F-AP-05  | AI provenance | v1.x | Approved records keep a "from AI" marker and a link to the source |
| F-AP-06  | No silent writes | MVP | Enforced architecturally: AI tools can only read or create proposals, and only `ApproveProposalUseCase` writes. Covered by tests |
| F-AP-07  | Edits & deletions | MVP | `propose_edit` / `propose_delete` name a record; **the app** looks it up and stores what it looks like now, so the review never depends on what the model claims. If any record changed or disappeared before approval, nothing is applied and the user is told. Editing a logged workout recomputes its burned kcal and the personal records |

## 9a. Home-screen Widgets (F-HW)

Native Android widgets in the app's design, in the app's language and units. They always follow the light/dark mode of
the **phone**, not the theme chosen in the app. Buttons save without opening the app. They only show and save the
user's own records; what the AI estimates still goes through the approval gate in the app.

| ID       | Feature | Prio | Notes / Acceptance |
|----------|---------|------|--------------------|
| F-HW-02  | Workout | v1.x | The due, missed or next workout with Start, Skip (asks) and Move (today, tomorrow, other day in the app). While it runs: kg and reps with − / +, Log set, **Skip** (this set only, in every size but 1×1 and 2×1; a grey dot), Undo (takes back the last logged or skipped set), Finish. Skipped sets are not part of the log. Ends by itself after the last set. Small sizes log the prefilled values |
| F-HW-03  | Statistics | v1.x | Chosen per widget: an exercise, body weight, calories and protein, energy balance, workouts per week or records |
| F-HW-04  | Month | v1.x | Heat map: on target, over, under, nothing logged, a dot for a workout. One cell high: this week |
| F-HW-05  | Muscle balance | v1.x | Body figure, front and back: sets per muscle in the last 7 days in four shades of coral (0, 1–4, 5–9, 10+), and the least trained muscles |
| F-HW-06  | Sets and Widgets screen | v1.x | "Day page" (workout, muscle balance, one statistic) and "Progress page" (workout, weight, calories, month): several widgets arranged as one. Me → Widgets shows all of them with the user's data and adds them to the home screen |

Sizes (width × height): F-HW-02 to 04 in 1×1, 2×1, 2×2 and everything 3 or 4 wide; F-HW-05 in 2×2, 2×3 and everything
3 or 4 wide; the sets are 4 wide and 3 or more high. Sizes in between show the next smaller design. Not wanted: a
weigh-in widget and a food widget (F-HW-01, removed).

## 10. Later / Ideas

- Health Connect import of steps and burned kcal
- Reminders (on the day of a workout, meal logging)
- More languages (e.g. PT, NL, PL): one ARB file each, see Filestructure §6
- Wear OS companion

## 11. Non-Functional Requirements

- **Platform:** Android only. Flutter pinned with **fvm**.
- **Architecture:** MVVM-ish with Riverpod. See [Filestructure.md](Filestructure.md).
- **Offline-first:** everything except Open Food Facts lookups and AI requests works offline.
- **Privacy:** user data is stored only on the phone. It leaves the device only through Open Food Facts barcode lookups, requests the user makes to the AI provider they set up (question, attachment and the data the tools read), or an export the user starts.
- **Security:** API keys live in Android secure storage and are never logged or exported. Removing a provider deletes its key.
- **Testing:** unit tests for use cases and repos (in-memory DB), AI client tests per provider (fake HTTP), tool tests (validation, proposal-only) and widget tests for main screens.
