import 'package:flutter/material.dart';

import '../../core/time_format.dart';
import '../../l10n/app_localizations.dart';
import '../../study/domain/study.dart';

/// Entered data of a machine with a fixed cycle time.
typedef MachineFields = ({String name, int cycleMicros, bool parallel});

/// Asks for name, cycle time (in [unit]) and whether the machine works in
/// parallel with the last group member. Null if cancelled.
Future<MachineFields?> showMachineDialog(
  BuildContext context,
  TimeUnit unit, {
  bool canBeParallel = true,
}) {
  final l = AppLocalizations.of(context);
  final name = TextEditingController();
  final cycle = TextEditingController();
  final formKey = GlobalKey<FormState>();
  var parallel = false;
  return showDialog<MachineFields>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(l.addMachine),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.addMachineHint,
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                TextFormField(
                  key: const Key('machineNameField'),
                  controller: name,
                  autofocus: true,
                  decoration: InputDecoration(labelText: l.nameLabel),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? l.nameRequired : null,
                ),
                TextFormField(
                  key: const Key('machineCycleField'),
                  controller: cycle,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText:
                        '${l.averageCycleTime} [${inputUnitLabel(unit)}]',
                  ),
                  validator: (v) => parseTimeInput(v ?? '', unit) == null
                      ? l.invalidTime
                      : null,
                ),
                if (canBeParallel)
                  SwitchListTile(
                    key: const Key('machineParallelSwitch'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.parallelToPrevious),
                    value: parallel,
                    onChanged: (v) => setState(() => parallel = v),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const Key('saveMachineButton'),
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(ctx, (
                name: name.text.trim(),
                cycleMicros: parseTimeInput(cycle.text, unit)!,
                parallel: parallel,
              ));
            },
            child: Text(l.save),
          ),
        ],
      ),
    ),
  );
}

/// Asks for a new cycle time in [unit]; null if cancelled.
Future<int?> showCycleTimeDialog(BuildContext context, TimeUnit unit) {
  final l = AppLocalizations.of(context);
  final cycle = TextEditingController();
  final formKey = GlobalKey<FormState>();
  return showDialog<int>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.setCycleTime),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.setCycleTimeHint, style: Theme.of(ctx).textTheme.bodySmall),
            TextFormField(
              key: const Key('cycleTimeField'),
              controller: cycle,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: '${l.averageCycleTime} [${inputUnitLabel(unit)}]',
              ),
              validator: (v) =>
                  parseTimeInput(v ?? '', unit) == null ? l.invalidTime : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        FilledButton(
          key: const Key('saveCycleTimeButton'),
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            Navigator.pop(ctx, parseTimeInput(cycle.text, unit));
          },
          child: Text(l.save),
        ),
      ],
    ),
  );
}

/// Entered buffer data; [remove] when the user removes the buffer.
/// [minDwellMicros] is 0 without a minimum dwell time.
typedef BufferFields = ({
  int capacity,
  int storeMicros,
  int retrieveMicros,
  int minDwellMicros,
  bool remove,
});

/// Asks for the places, the store/retrieve times and the optional minimum
/// dwell time (in [unit]) of a buffer. With [existing] values the dialog
/// edits and offers removing it.
Future<BufferFields?> showBufferDialog(
  BuildContext context,
  TimeUnit unit, {
  ({int capacity, int storeMicros, int retrieveMicros, int minDwellMicros})?
  existing,
}) {
  final l = AppLocalizations.of(context);
  String time(int micros) => formatNumber(
    unit.fromMicros(micros),
    unit == TimeUnit.hm ? 2 : 3,
  ).replaceFirst(RegExp(r'\.?0+$'), '');
  final capacity = TextEditingController(
    text: existing == null ? '' : '${existing.capacity}',
  );
  final store = TextEditingController(
    text: existing == null ? '' : time(existing.storeMicros),
  );
  final retrieve = TextEditingController(
    text: existing == null ? '' : time(existing.retrieveMicros),
  );
  final minDwell = TextEditingController(
    text: existing == null || existing.minDwellMicros <= 0
        ? ''
        : time(existing.minDwellMicros),
  );
  final formKey = GlobalKey<FormState>();
  String? timeError(String? v) =>
      parseTimeInput(v ?? '', unit) == null ? l.invalidTime : null;
  final label = inputUnitLabel(unit);
  return showDialog<BufferFields>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(existing == null ? l.addBuffer : l.editBuffer),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.bufferHint, style: Theme.of(ctx).textTheme.bodySmall),
              TextFormField(
                key: const Key('bufferCapacityField'),
                controller: capacity,
                autofocus: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.bufferCapacity),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  return n == null || n <= 0 ? l.invalidCount : null;
                },
              ),
              TextFormField(
                key: const Key('bufferStoreField'),
                controller: store,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '${l.bufferStoreTime} [$label]',
                ),
                validator: timeError,
              ),
              TextFormField(
                key: const Key('bufferRetrieveField'),
                controller: retrieve,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '${l.bufferRetrieveTime} [$label]',
                ),
                validator: timeError,
              ),
              TextFormField(
                key: const Key('bufferMinDwellField'),
                controller: minDwell,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '${l.bufferMinDwellTime} [$label]',
                  helperText: l.bufferMinDwellHint,
                  helperMaxLines: 4,
                ),
                // Optional: empty means no minimum dwell time.
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? null : timeError(v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (existing != null)
          TextButton(
            key: const Key('removeBufferButton'),
            onPressed: () => Navigator.pop(ctx, (
              capacity: 0,
              storeMicros: 0,
              retrieveMicros: 0,
              minDwellMicros: 0,
              remove: true,
            )),
            child: Text(l.removeBuffer),
          ),
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        FilledButton(
          key: const Key('saveBufferButton'),
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            Navigator.pop(ctx, (
              capacity: int.parse(capacity.text.trim()),
              storeMicros: parseTimeInput(store.text, unit)!,
              retrieveMicros: parseTimeInput(retrieve.text, unit)!,
              minDwellMicros: minDwell.text.trim().isEmpty
                  ? 0
                  : parseTimeInput(minDwell.text, unit)!,
              remove: false,
            ));
          },
          child: Text(l.save),
        ),
      ],
    ),
  );
}

/// Entered conveyor data; [remove] when the user removes the conveyor.
typedef ConveyorFields = ({int capacity, int transportMicros, bool remove});

/// Asks for the transport time (in [unit]) and the parts that can jam on a
/// conveyor. With [existing] values the dialog edits and offers removing it.
Future<ConveyorFields?> showConveyorDialog(
  BuildContext context,
  TimeUnit unit, {
  ({int capacity, int transportMicros})? existing,
}) {
  final l = AppLocalizations.of(context);
  final time = TextEditingController(
    text: existing == null
        ? ''
        : formatNumber(
            unit.fromMicros(existing.transportMicros),
            unit == TimeUnit.hm ? 2 : 3,
          ).replaceFirst(RegExp(r'\.?0+$'), ''),
  );
  final places = TextEditingController(
    text: existing == null ? '' : '${existing.capacity}',
  );
  final formKey = GlobalKey<FormState>();
  return showDialog<ConveyorFields>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.conveyorTitle),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.conveyorHint, style: Theme.of(ctx).textTheme.bodySmall),
              TextFormField(
                key: const Key('conveyorTimeField'),
                controller: time,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '${l.conveyorTime} [${inputUnitLabel(unit)}]',
                ),
                validator: (v) => parseTimeInput(v ?? '', unit) == null
                    ? l.invalidTime
                    : null,
              ),
              TextFormField(
                key: const Key('conveyorPlacesField'),
                controller: places,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.conveyorPlaces),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  return n == null || n <= 0 ? l.invalidCount : null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (existing != null)
          TextButton(
            key: const Key('removeConveyorButton'),
            onPressed: () => Navigator.pop(ctx, (
              capacity: 0,
              transportMicros: 0,
              remove: true,
            )),
            child: Text(l.removeBuffer),
          ),
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        FilledButton(
          key: const Key('saveConveyorButton'),
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            Navigator.pop(ctx, (
              capacity: int.parse(places.text.trim()),
              transportMicros: parseTimeInput(time.text, unit)!,
              remove: false,
            ));
          },
          child: Text(l.save),
        ),
      ],
    ),
  );
}

/// Asks for a whole number from 1 (equal machines of a member, parts per
/// cycle). Null if cancelled.
Future<int?> showCountDialog(
  BuildContext context, {
  required String title,
  required String hint,
  required int initial,
}) {
  final l = AppLocalizations.of(context);
  final count = TextEditingController(text: '$initial');
  final formKey = GlobalKey<FormState>();
  int? parse(String? v) {
    final n = int.tryParse((v ?? '').trim());
    return n == null || n < 1 || n > Study.maxCount ? null : n;
  }

  return showDialog<int>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(hint, style: Theme.of(ctx).textTheme.bodySmall),
              TextFormField(
                key: const Key('countField'),
                controller: count,
                autofocus: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.countLabel),
                validator: (v) => parse(v) == null ? l.countInvalid : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        FilledButton(
          key: const Key('saveCount'),
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            Navigator.pop(ctx, parse(count.text));
          },
          child: Text(l.save),
        ),
      ],
    ),
  );
}
