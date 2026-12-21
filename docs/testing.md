# Testing strategy

> When to read: before writing tests or changing the test setup.

## Test suite

`flutter_test` (bundled with the SDK) – covers pure Dart unit tests and widget tests in one runner, no extra dependency. Device integration tests (only where hardware behaviour must be proven) use `integration_test` under `tests/integration/`.

## TDD flow (mandatory)

1. Red: write the test, run it, confirm it fails for the expected reason.
2. Green: write the minimal code until it passes.
3. Refactor: clean up, tests stay green.

## Commands

```bash
flutter test tests/                                        # all tests
flutter test tests/recording/engine_test.dart              # one file
flutter test tests/recording/engine_test.dart --plain-name "first step active on start"
flutter test tests/ --coverage                             # coverage to coverage/lcov.info
flutter test tests/integration/<file>_test.dart -d <device-id>   # on device/emulator
```

Note: with an empty `tests/` folder Flutter reports "No test files were passed" – that is expected until the first test exists. Never create `test/`.

## Which tests to run

- Change in `lib/<feature>/` → `flutter test tests/<feature>/`.
- Change in shared code (`lib/core/`, DB schema, l10n, formatters) → full suite.
- Always run the full suite before finishing a task.

## Done criteria

A change is done when all of these hold:

1. `flutter test tests/` passes.
2. `flutter analyze` reports no issues.
3. `dart format --output=none --set-exit-if-changed .` exits with 0.
4. No existing test was changed, deleted or weakened (unless explicitly requested).

## Hard rules

- A failing test means fixing the implementation, not the test.
- At most 3 repair attempts per failing test; then stop and report.
- Changing an existing test requires a stated reason and approval.

## Test structure

- `tests/` mirrors `lib/`: `lib/recording/domain/engine.dart` → `tests/recording/domain/engine_test.dart`.
- Unit tests for all domain logic (engine, statistics, formatters, parsers, export builders). Widget tests for screens with Riverpod `ProviderScope(overrides: [...])`.
- Time is always faked: inject a `FakeClock`; never use real delays or `sleep` in tests.
- Excel exports are decoded with `Excel.decodeBytes` and checked for values, formulas, column widths, row heights, colours, borders and number formats (`tests/export/xlsx_layout_test.dart`). The decoder of excel 4.0.6 does not read the horizontal alignment or the underline back; those are checked on a `SheetLayout` before encoding.
- Platform interfaces (keys, speech, video, frame decoding, foreground service) are replaced by fakes in `tests/fakes/` (`FakeFrameSource` returns a valid 1x1 PNG per frame). `fakePlatformOverrides()` also replaces `videoFilesProvider` by `FakeVideoFiles` (records deleted paths; pass `videoFiles:` to inspect them), so tests never delete real files. It also replaces `urlOpenerProvider` by `FakeUrlOpener` (records opened links, `result` sets what it reports; pass `urlOpener:`), so tests never start a browser.
- Under `flutter test` the platform is Android. Tests simulate iOS by overriding `platformFeaturesProvider` (e.g. with `PlatformFeatures.of(TargetPlatform.iOS)`). `videoPathsProvider` can be overridden with `VideoPaths(documentsDirectory: ...)` pointing at a temp directory.
- Native iOS unit tests (XCTest) live in `ios/RunnerTests/` and cover the Swift channel handler (`PlatformChannel` in `ios/Runner/AppDelegate.swift`). They run on macOS only, via `xcodebuild test` in `.github/workflows/ios.yml` or in Xcode; `flutter test` does not run them.
- The MCP server (`tests/mcp/`) is tested without a phone: `McpHttpServer` on a real loopback socket, the tools against an in-memory database (guide gates and `session_state` with a fake `McpGuideLibrary` of inline texts; `guide_read` and `cyclescope_batch` with fake tools in `tests/mcp/domain/`; the real guide assets through `rootBundle` after `TestWidgetsFlutterBinding.ensureInitialized()` in `tests/mcp/data/cyclescope_guides_test.dart`, which also checks that every gate names an existing section), the controller with fake token store, screen, LAN address and server starter; the settings section with a fake text sharer and a mocked clipboard channel.
- Database tests use an in-memory database: `openTestDatabase()` from `tests/helpers.dart` (independent instance per call, `singleInstance: false`).
- Widget tests: wrap with `ProviderScope(overrides: [databaseProvider.overrideWithValue(db)])` and `localizedApp(...)`; use `settle(tester)` after actions that hit the database (sqflite ffi needs real async via `runAsync`) and `tapVisible(tester, finder)` for widgets that may be scrolled out of the 800×600 test view.
- Screens with an endless ticker (recording screen): never `pumpAndSettle`; use `pumpFrames(tester)` for animations (tabs, snack bars, expansion tiles) and `usePhoneSize(tester)` for a realistic 392×872 surface.
- Slow real async work (PDF rendering, backup files) can outlast `settle`; wait for its effect with `settleUntil(tester, () => condition)` (bounded, 10 s). Found when CI (GitHub runner) was slower than local machines.
- Forms must not use lazy `ListView`s: off-screen fields would not be validated (found in Task_01).
- Hardware behaviour that cannot be automated is checked manually on a device and logged in the task notes.

## Screenshots

- `tests/screenshots/app_screenshots_test.dart` renders the main screens (EN + DE) with seeded sample data into `screenshots/<lang>/`, plus the complete PDF report of the sample line as `screenshots/<lang>/report.pdf` (exported through the group share menu with a fake sharer) for the sample report on the website. It is skipped in normal runs and enabled with `flutter test tests/screenshots --dart-define=SCREENSHOTS=true`.
- `tests/screenshots/store_screenshots_test.dart` renders the store screens (phone and 13" tablet, EN + DE) from the demo data into the git-ignored `store/raw/`. It is skipped unless `--dart-define=STORE_SCREENSHOTS=true` is set, so CI never runs it; `tool/generate_store_assets.py` frames the result.
- Real fonts (Roboto, Material Icons) are loaded from `$FLUTTER_ROOT/bin/cache/artifacts/material_fonts`; shadows are switched on per test (`debugDisableShadows`) and switched off again before the test ends.
- CI: `.github/workflows/screenshots.yml` runs the full suite and the generator on every push to `main` (Ubuntu, Flutter pinned to the local version) and commits changed images. The report PDF embeds its creation time and a random ID, so the workflow keeps the committed PDF when its text (`pdftotext`) is unchanged. Do not commit locally rendered screenshots; CI is the single source.
- New screens or major UI changes: add a scene to the generator (scenes 08 group, 09 revisions, 10 line analysis, 11 simulation, 12 machines served by loaders in the group, 13 the same station in the line analysis, 14 plant with areas in the group screen, 15 plant line analysis with the areas card – both from the demo plant).

---
Maintenance: update this file immediately when the test suite or strategy changes.
