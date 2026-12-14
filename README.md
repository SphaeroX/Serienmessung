# CycleScope

Time and motion study stopwatch for Android and iOS (Flutter): define work steps, record cycles via volume keys (Android) or from video, and analyse step times and the real cycle time.

## Features

- **Studies**: time study (fixed step sequence), video study, simple stopwatch with laps and step timer (free order). Operation via the volume keys (Android), special times for unforeseen interruptions.
- **Analysis**: sum, mean, median, min/max, spread per step and cycle; real cycle time by mean, median or IQR-filtered. Units HM, seconds, mm:ss.SSS and TMU.
- **Groups**: collect studies in a fixed order (e.g. the machines of a production line), move or copy studies between groups. Deleting a group keeps its studies or, if you tick the option, deletes them with it. Machines can work **in parallel** (one station) – sharing the work, or each making a part of one unit so that the station **waits for its slowest machine** – a study can stand for **several equal machines** (×n), and machines without a measurement get a **fixed average cycle time**.
- **Areas (nested groups)**: a group can contain whole groups as **areas**, so a large plant is measured area by area (also on several devices, shared as files) and put together again. The line analysis, simulation and reports then cover the whole plant with an overview per area (cycle time alone, bottleneck area, utilization); buffers and conveyors can stand between areas. An existing group can be split into areas and an area dissolved again without changing the line.
- **Revisions**: measure a study again later (e.g. a year later); earlier rounds are archived and the deviations per step and cycle time are shown. When the last measurement is older than a set number of days (default 10), the app offers a new measurement.
- **Line analysis**: the group as a whole – sum of cycle times, lead time of one part, bottleneck (line cycle time), line balance, output per hour, stacked bar chart per station – plus the **failure risk** per machine (output while it is down, standstill for stations without a spare machine).
- **Special cycles and planned stops** per machine: "every N parts extra time" (e.g. taking a measuring part) and "every X hours a stop" (e.g. a tool change); the line analysis uses the resulting effective cycle time.
- **Machines served by loaders**: members of a station either share the parts (the machines) or handle every part (e.g. loaders on a shared rail). Each member is measured as a study of its own; waiting for a machine or for material is marked as waiting time and left out of the line. The app shows the station cycle time, the bottleneck (a loader or the machines), utilization and waiting time per member, and a table for 1–6 machines that tells from which number on another machine brings nothing. Unequal machines are possible. In the line the station counts as one.
- **Conveyors, buffers and simulation**: conveyors between stations (measured transport time, parts that can jam on them) and buffers (places, store and retrieve time) store parts only on a jam and empty themselves again. A buffer can optionally get a minimum dwell time (e.g. an oven): then every part goes through it and stays at least that long. A simulation plays the line through for a shift, 24 hours or a free period – optionally with a machine failure – and shows the parts made and lost with and without buffers, buffer fill and station utilization.
- **Exports**: CSV, Excel and PDF per study; group reports as a PDF with cover, clickable contents, line analysis, buffers and failure risk (with simulated losses for an assumed failure), and as a linked Excel workbook (contents with links, line formulas on the study sheets). All reports name the revision and the time of the last measurement.
- **Data**: local only (SQLite, no network calls of its own), backup and restore via a JSON file (includes groups and revisions); share selected studies or whole groups with colleagues and import their files (import button or "Open with CycleScope").
- **AI access (MCP, Android)**: Settings → "Local MCP server" lets an AI agent such as Claude Code on a computer in the same network create and change studies (simple, time study, step timer, with steps), groups, areas, stations, buffers and conveyors. The server runs only while the app is open and needs an access token; the settings copy or share the ready-made `claude mcp add` command.
- **Demo data**: Settings → "Load demo data" adds one sample housing line that shows everything (three machines served by three loaders, parallel machines, a station that waits for its slowest machine, buffers, conveyors, special cycles, revisions, special times) and a changeover study to try out every feature; your own data stays untouched.

- Agent / developer rules: [AGENTS.md](AGENTS.md)
- Project brief: [docs/project-brief.md](docs/project-brief.md)
- Roadmap: [Roadmap/README.md](Roadmap/README.md)

```bash
flutter pub get
flutter test tests/
flutter run
```

## Download

- **iOS (iPhone & iPad)**: [App Store](https://apps.apple.com/us/app/cyclescope-time-study/id6835546516)
- **Android**: signed APKs are on the [Releases page](https://github.com/SphaeroX/Serienmessung/releases). A release is built by pushing a version tag (`git tag v1.13.0 && git push origin v1.13.0`), see [release.yml](.github/workflows/release.yml).

## Screenshots

Rendered automatically on every push to `main` by the [Screenshots workflow](.github/workflows/screenshots.yml) (`tests/screenshots`). German versions: [screenshots/de](screenshots/de).

| Studies | Live recording | Analysis | Video study |
|---|---|---|---|
| <img src="screenshots/en/01_study_list.png" width="200"> | <img src="screenshots/en/03_recording_live.png" width="200"> | <img src="screenshots/en/05_analysis.png" width="200"> | <img src="screenshots/en/06_video_study.png" width="200"> |

| New study | Cycles | Settings |
|---|---|---|
| <img src="screenshots/en/02_new_study.png" width="200"> | <img src="screenshots/en/04_cycles.png" width="200"> | <img src="screenshots/en/07_settings.png" width="200"> |

| Group | Revisions | Line analysis | Simulation |
|---|---|---|---|
| <img src="screenshots/en/08_group.png" width="200"> | <img src="screenshots/en/09_revisions.png" width="200"> | <img src="screenshots/en/10_line.png" width="200"> | <img src="screenshots/en/11_simulation.png" width="200"> |
