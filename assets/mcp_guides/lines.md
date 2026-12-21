<!-- Guide for AI agents, served by the MCP tool guide_read (lib/mcp/data/cyclescope_guides.dart). -->

# Modelling a production line (CycleScope)

Guiding principle: **model the line as the parts flow through it: every machine one study, in the order the part meets them, and only the buffers and conveyors that really hold parts.**

A group is a line. The app computes the line cycle time, the bottleneck, utilization and waiting per machine, and simulates the line with failures, from the times measured in its studies. A wrong structure gives confident wrong figures, so get the structure right before anybody measures.

## 0. Setup

- Read **studies** first: every member of a line is a study, set up as that guide says.
- **Read `session_state`**, then `list_groups`: the line may exist already. `get_group` shows its members in order with their station numbers.
- **Task list:** list the machines in flow order → create the group → create or move the studies in order → stations (parallel, coupled, count) → buffers and conveyors → areas for a large plant → check with `get_group`.

## 1. Members and order

- **One study per machine or work place**, usually a `timeStudy` named after it. `create_study` with `groupId` appends it to the line; `move_study` moves an existing one to the end of a line (it loses its station settings).
- **Order is the flow of the part.** Create them in that order, or fix it afterwards with `reorder_group`, which needs every member exactly once.
- **Every member is measured over its whole own cycle.** Steps where it only waits for parts are waiting steps (studies, "Waiting steps"); they keep a starved machine from looking slow.

## 2. Stations

Consecutive members form one station only when they are marked `parallel`; otherwise each member is a station of its own.

- **`parallel: true`**: the member works next to the member before it, in the same station. Use it for two or more machines that do the same operation and share the parts. The station's cycle time is then 1 / Σ(1 / machine cycle time).
- **`coupled: true`**: in a station with several members, this member handles **every** part instead of sharing them, such as a loader or handling robot that serves both machines. The station is then as slow as its slowest coupled member, or the shared machines together.
- **`count`** (1-99): the number of equal machines this one study stands for, measured once. For a coupled member it is the number of parts it handles per cycle (a gripper that takes two parts: 2).
- **Trap:** a second identical machine measured as its own study is `parallel`; the same machine standing for three is `count: 3`, not three studies.

## 3. Buffers and conveyors

<!-- read when: before the first set_buffer or set_conveyor -->

A buffer or a conveyor stands **before** a station: give the `studyId` of the station's first member (a parallel member is refused), or `areaId` for one before an area.

- **Buffer** (`set_buffer`): `capacity` places, `storeSeconds` and `retrieveSeconds` for putting a part in and taking it out.
  - **Without `minDwellSeconds`** it only fills when the station after it jams, and decouples the stations. This is the usual store between machines.
  - **With `minDwellSeconds`** every part goes through it and stays at least that long, such as an oven, a drying or a cooling section. It is then part of the process and its places limit the output.
- **Conveyor** (`set_conveyor`): `capacity` = parts that fit on it, `transportSeconds` = the time one part needs to travel it.
- **`capacity: 0` removes** the buffer or conveyor.
- **Only what exists.** Do not invent buffers to make the line look better; ask the person for places and times. A buffer before the first station is fed from a supply that always has parts.

## 4. Areas for a large plant

- An **area** is a group inside a group (`create_group` with `parentId`, or `move_group`). Each area can be measured on its own, even on another phone, and the plant puts the areas together again as one line.
- An area is a member of its parent's line like a study; a buffer or conveyor can stand before it (`areaId`).
- Use areas when a plant has more than about fifteen machines or clear sections (pre-assembly, paint shop, final assembly). For a small line they only add clicks.

## 5. Checking

`get_group` after the structure is done: the members in flow order, the station numbers ("2" for both members of a parallel station), coupled and count, every buffer and conveyor before the right station. Tell the person the line as stations in a few lines, in their language, and what still has to be measured.
