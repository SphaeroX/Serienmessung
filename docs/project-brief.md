# Project brief

> When to read: when goal, scope or non-goals of the project are unclear.

## Goal and audience

Rebuild an existing Android "time study stopwatch" app as a better Flutter app for industrial engineers and REFA/MTM practitioners doing time studies on the shop floor, usually one-handed with a phone. Focus: fast, low-error recording (blind operation via volume keys) and a clean analysis yielding the real cycle time.

## Core features

- Create a study: name, optional description, mode; for time study and step timer the steps are entered in a text area, one line per step, with push-to-talk dictation (wide button below the field: hold = dictate, release = stop). Video studies start without steps.
- Modes: Time study (fixed step sequence, cycles), Video study, Simple (stopwatch with laps), Step timer (free order).
- Recording: on start, step 1 is immediately active; "next" closes the current step and starts the next; after the last step a new cycle begins. The current step is always shown prominently.
- Volume keys: up short = next step (before the start it starts the recording, so the start is never missed), up held = special time (interruption, separate entry with optional note, excluded from cycle time), down = start/stop.
- Recording continues in background / with screen off and survives app crashes.
- Edit afterwards: view cycles, delete whole cycles or single measurements, rename and reorder step definitions – either as a list or as a text area (one line per step; edited lines keep their recorded times).
- Analysis per step and cycle: sum, mean, median, min, max, spread; real cycle time with selectable method (mean, median, IQR-cleaned); special times always excluded. Units: HM, seconds, mm:ss.SSS, TMU; the unit picked in the analysis becomes the default unit, so the next analysis starts with the last chosen one. A notes field above the figures holds free notes per study (saved while typing); it is one line in the overview and grows to a large writing area while focused (tap outside to shrink it).
- Video study: import video, play with speed 0.25×–2× and frame stepping (at the video's real frame rate; the frames around the position are decoded in advance so a step shows at once), pinch to zoom and pan the video (double tap or reset button = whole picture), mark steps via button or volume key, smooth 60 fps timeline, drag markers. Two marker buttons side by side: STEP (next step) and CYCLE (end the cycle). Steps are defined in the video: in the first cycle every STEP marker creates a new step; CYCLE ends the cycle, asks for the step names and fixes them as the sequence. In later cycles CYCLE ends the cycle early (remaining steps are skipped) and the next cycle starts at step 1. The steps can then be copied into a new live time study. The screen has three tabs: Mark (video, transport, timeline, current step, marker buttons), Cycles and Analysis; only the Mark tab shows the video, so the lists get the whole screen, and leaving it pauses playback. Tabs switch by tapping only (swiping pans the video). Deleting the last cycles frees the video again for new markers; replacing the video asks whether to delete or keep the recorded cycles and always starts a new marker run.
- Groups and lines: studies in a set order as a production line (parallel machines, buffers, conveyors, special cycles, simulation, failure risk). Members of a station either share the parts or handle every part (e.g. loaders serving several machines), and a member can stand for several equal machines. Every member is measured over its whole own cycle; steps that only wait for a machine or for material are marked as waiting time and left out of the line. For a station with both kinds the app shows the station cycle time (slowest member handling every part or the machines together), the bottleneck, utilization and waiting time per member, and from how many machines on another machine brings nothing.
- Areas (nested groups): a group can contain whole groups as areas, so a large plant is split into areas that are measured and evaluated on their own (also on several devices, merged via shared files) and put together as one line again: line analysis, simulation, failure risk and reports cover the whole plant with figures per area; buffers and conveyors can stand between areas; members can be grouped into an area and an area dissolved without changing the line.
- Recording screen: total/step time tiles, current-step overlay and the control bar are only shown on the Live tab; the Cycles and Analysis tabs use the full height.
- Export CSV, Excel (.xlsx), PDF report (all include the study notes); backup/restore file (includes the notes); select several studies or groups to share, export or delete them, and import files others shared (a shared group contains all its studies), via the import button or by opening the file with CycleScope from mail, messenger or files app.
- Settings: theme, default unit, cycle-time method, vibration, hardware keys, keep screen on, notifications, language.

## Non-goals

- Standard time (performance rating, allowances) – later at the earliest.
- Cloud sync, accounts, any backend.
- "Send feedback" / "Rate app".

## Constraints

- Android and iOS (volume keys and the recording notification on Android only).
- Offline only, all data on device. The optional local MCP server (Android, off by default) only listens in the local network while the app is open; the app makes no outgoing calls.
- English-first UI with German translation; code and identifiers in English.

## Open decisions

- Manual correction of single times (currently: delete only).
- Dictation: one recording = one new line (assumption).
- Video: link vs. copy into app storage (assumption: link with persistent URI permission).
- Minimum Android version (assumption: API 26).

---
Maintenance: update this file when goals or scope change.
