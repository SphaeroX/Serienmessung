<!-- Guide for AI agents, served by the MCP tool guide_read (lib/mcp/data/cyclescope_guides.dart). -->

# Setting up a study (CycleScope)

Guiding principle: **set up a study so that the person on the shop floor can measure it without thinking: one mode that fits the work, steps they can see begin and end, nothing measured twice.**

CycleScope runs on the person's phone. Every change you make shows in the app at once; times are only measured there, live or from a video. These tools set up studies, steps and lines: they never record or edit times.

## 0. Setup

- **Read `session_state` first.** It says how many studies and lines there are, which study is recording right now and which guides you have read. Read it again after your changes.
- **Ids come from the lists.** `list_studies` (optionally per group) and `list_groups` give the ids; `get_study` gives the steps with their ids and waiting flags.
- **Durations are seconds** in every argument and answer.
- **The person may be recording.** A study that is recording (`recording: true`) refuses changes to its mode and deletion. Leave it alone and tell the person.
- **Task list:** understand the work → pick the mode → name the steps → mark waiting steps → check with `get_study`.

## 1. Picking the mode

Ask what the person wants to learn, then pick:

- **`timeStudy`** (detailed time study): a fixed sequence of work steps that repeats every cycle, such as a machine cycle or an assembly station. Gives time per step and the real cycle time. The default for REFA work.
- **`stepTimer`**: steps that happen in any order and any number of times, such as a set-up, maintenance or a mixed work place. Gives time per step, no cycles.
- **`simple`**: a stopwatch with laps, no steps. When only the whole cycle matters, or the person says "a normal measurement".
- **`video`**: needs a video file on the phone. You cannot create one here (`unavailable`): tell the person to import the video in the app.

When the person names a machine in a line, it is usually a `timeStudy` named after the machine, so that the line can use its cycle time.

## 2. Naming steps

- **One step = one observable piece of work with a clear end point** the person can see without looking at the phone: "Insert part", "Clamp", "Machining", "Unload", "Inspect".
- **Order them as they happen.** For a `timeStudy` the order is the cycle; after the last step a new cycle starts.
- **Short names, unique within the study.** The person taps "next" at each end point; a name of two or three words reads at a glance.
- **Not too fine.** Steps shorter than about two seconds cannot be tapped reliably live. Merge them, or suggest a video study.
- **Not too coarse.** A step that mixes work and waiting hides the waiting. Split it.
- **Use the person's words.** The language of the steps is the person's language, not English.

## 3. Waiting steps

A step that only waits (for the machine, for material, for the operator) is marked in `waiting` of `set_steps`. The line leaves it out of the station time, so a machine that waits for parts does not look slow. Mark waiting only what is pure waiting; a step that waits and works is work.

## 4. Changing a study

<!-- read when: before changing the steps or the mode of a study that has times -->

- **`set_steps` replaces the whole list.** A step with the same name keeps its recorded times; a similar name renames the step and keeps its times; every step not in the new list is deleted **with its times**. Read `get_study` first and send the complete new list.
- **`change_study_mode` deletes every time and revision** of the study. With times it refuses with `needs_confirmation`: tell the person how many cycles would be lost and only call again with `deleteTimes: true` when they say so.
- **`copy_study`** is the safe way to try another set-up: the copy has the steps and times, the original stays.
- **Video studies** are changed and deleted only in the app.

## 5. Checking

`get_study` after every change: the steps in order, the waiting flags, the mode. Tell the person what you set up in a few lines, in their language, with the names as the app shows them.

## 6. Refusals

<!-- read when: a tool refuses a call -->

A refused call answers `{ "error": { "code", "message" } }`. The message says what to correct.

- `invalid_input`: the arguments do not fit. Correct them and call again.
- `not_found`: an id that does not exist. Read the list again; the person may have deleted it in the app.
- `invalid_state`: the call does not apply to the data as it stands, such as a recording study or a station setting for a study in no group. Read `session_state` or `get_study`, then decide.
- `needs_confirmation`: the call would destroy recorded times. Ask the person; never confirm on your own.
- `unavailable`: only the app can do it (video studies). Tell the person what to do there.
- `internal`: a fault of the app. Say so and stop; do not retry in a loop.
