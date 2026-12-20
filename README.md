# Sari POS | Start here

For the [web owner portal](portal/README.md), run `npm ci` and `npm run dev` inside `portal/`. The Flutter browser demo below is a separate preview.

The owner approved POS-001 on 15 December 2026. The browser preview still uses the in-memory demo. POS-002 adds local SQLite storage for fictional cash sales on Android and iOS. Only confirmed sales survive a restart. Check the last saved receipt on Home before repeating a sale after an interruption.

Read the [architecture](docs/ARCHITECTURE.md), [database design and ER diagram](docs/DATABASE.md), [offline and security strategy](docs/OFFLINE_AND_SECURITY.md) and [test plan](docs/TESTING.md) alongside the [approved requirements](docs/PRD.md).

## Run the demo

Use Flutter 3.50.3 with Dart 3.14.3. Run `flutter pub get`, then `flutter devices`. For the Android trial, use an Android SDK, JDK and connected phone. Install with `flutter run --release -d <device-id>` before enabling airplane mode. iOS builds require macOS and Xcode. Use `flutter run -d chrome` for a browser preview.

Start **New Sale**, tap Coffee twice and Soap once, then **Review & Pay**. Try ₱40, Exact Amount and ₱100. Confirm and check ₱55 change. See the [full cashier script](TASKS.md) and [verification results](STATUS.md).

Run `dart format lib test`, `flutter analyze` and `flutter test` for changes. To serve a local preview with bundled web rendering assets, run `flutter build web --no-web-resources-cdn` and serve only `build/web` on localhost.

## Database development

Run `flutter test test/database` for temporary file-backed SQLite tests. After editing [schema.drift](lib/infrastructure/database/schema.drift), regenerate bindings with `dart run build_runner build`. Keep schema changes versioned. The initial fixture and its stock limits are described in [DATABASE.md](docs/DATABASE.md). No real records or cloud credentials are needed.

## Original project workflow (historical)

Open this folder as a project in Codex. Start one conversation and paste the first prompt below. Role names are instructions for the conversation. No separate accounts or agents are needed.

## 1. Product manager

> Read AGENTS.md and TASKS.md. Act as my product manager. Walk me through POS-001 as a cashier. Show me two simple text layouts for a small phone and recommend one. Ask only about choices that change the checkout flow. Wait for my selection before coding.

## 2. Architect and designer

> Record my chosen flow in TASKS.md. Act as architect and UI designer. Sketch the chosen screen, define the checkout states and propose the smallest Flutter implementation. Keep calculation logic testable outside the widget. Check flutter doctor -v and flutter devices if available. Report any setup gaps. No cloud setup.

## 3. Flutter developer and QA

> Implement POS-001 from TASKS.md. If needed, initialize Flutter in this folder with flutter create --platforms=android,ios,web --project-name sari_pos . Preserve the project instructions and task files. Use mock products only. Write calculation and widget tests, run formatting, flutter analyze and flutter test. Fix introduced failures. Run on an available target and tell me how to try the checkout. Update STATUS.md with actual results.

## 4. Independent review

Start a fresh conversation in the same project after implementation. Save all files first.

> Act as a read-only code reviewer. Read AGENTS.md, TASKS.md and STATUS.md. Inspect the implementation including new files. Check each POS-001 criterion, especially double taps and insufficient cash. Run relevant tests if possible. Report defects with reproduction steps and file locations. Distinguish untested behavior from confirmed failures. Do not edit source files.

## 5. Close the loop

Return to the original conversation with any findings.

> Resolve confirmed findings, add regression tests, rerun checks and update STATUS.md. Keep POS-001 pending my manual check. Do not start POS-002 yet.

Try the cashier script in TASKS.md. Report what happened. Once satisfied, ask Codex to record acceptance and plan POS-002.
