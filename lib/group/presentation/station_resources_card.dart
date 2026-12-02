import 'package:flutter/material.dart';

import '../../core/time_format.dart';
import '../../l10n/app_localizations.dart';
import '../domain/line_analysis.dart';
import '../domain/station_resources.dart';

/// Name of a station member with its count: "Machine ×3", "Loader (2 parts
/// per cycle)".
String resourceName(AppLocalizations l, StationResource r) => !r.coupled
    ? (r.factor == 1 ? r.name : l.memberMachineCount(r.name, r.factor))
    : (r.factor == 1 ? r.name : l.memberPartsPerCycle(r.name, r.factor));

/// The members of the mixed [station]: time per part, utilization and
/// waiting time of each, and the station cycle time for 1 to 6
/// machines.
class StationResourcesCard extends StatelessWidget {
  const StationResourcesCard({
    super.key,
    required this.station,
    required this.time,
    required this.locale,
  });

  final LineStation station;

  /// Formats a time in µs in the unit of the screen.
  final String Function(double micros) time;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final res = station.resources!;
    final pos = station.position;
    final small = theme.textTheme.bodySmall;
    final head = theme.textTheme.labelSmall;
    TextStyle? mark(bool on) => on
        ? small?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.error,
          )
        : small;
    Widget cell_(Widget child, {bool right = true}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
      child: Align(
        alignment: right ? Alignment.centerRight : Alignment.centerLeft,
        child: child,
      ),
    );
    final options = res.options();
    final best = res.bestSharedCount;
    final slowest = res.slowestCoupled;
    final machines = res.resources
        .where((r) => !r.coupled)
        .fold<int>(0, (a, r) => a + r.factor);
    return Card(
      key: Key('stationResources_$pos'),
      margin: const EdgeInsets.fromLTRB(16, 0, 0, 8),
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.stationResources, style: theme.textTheme.titleSmall),
            const SizedBox(height: 2),
            Text(l.stationResourcesHint, style: small),
            const SizedBox(height: 8),
            if (!res.measured)
              Text(l.stationResourcesNotMeasured, style: mark(true)),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(2.2),
                1: FlexColumnWidth(),
                2: FlexColumnWidth(),
                3: FlexColumnWidth(),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  children: [
                    cell_(Text(l.resourceColumn, style: head), right: false),
                    cell_(Text(l.perPartColumn, style: head)),
                    cell_(Text(l.utilizationColumn, style: head)),
                    cell_(
                      Text(
                        l.waitingPerCycleColumn,
                        style: head,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
                for (final (i, r) in res.resources.indexed)
                  TableRow(
                    children: [
                      cell_(
                        Text(
                          resourceName(l, r),
                          key: Key('resource_${pos}_$i'),
                          style: mark(r.isBottleneck),
                        ),
                        right: false,
                      ),
                      cell_(
                        Text(
                          r.perPart == null ? '–' : time(r.perPart!),
                          key: Key('resourcePerPart_${pos}_$i'),
                          style: mark(r.isBottleneck),
                        ),
                      ),
                      cell_(
                        Text(
                          r.utilization == null
                              ? '–'
                              : '${formatNumber(r.utilization! * 100, 1, locale: locale)} %',
                          key: Key('resourceUtilization_${pos}_$i'),
                          style: small,
                        ),
                      ),
                      cell_(
                        Text(
                          r.idlePerCycle == null ? '–' : time(r.idlePerCycle!),
                          key: Key('resourceWaiting_${pos}_$i'),
                          style: small,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            if (options.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l.machineOptionsTitle, style: theme.textTheme.labelLarge),
              Table(
                columnWidths: const {
                  0: FlexColumnWidth(),
                  1: FlexColumnWidth(),
                  2: FlexColumnWidth(1.6),
                },
                children: [
                  TableRow(
                    children: [
                      cell_(Text(l.machinesColumn, style: head), right: false),
                      cell_(
                        Text(
                          l.stationCycleTime,
                          style: head,
                          textAlign: TextAlign.right,
                        ),
                      ),
                      cell_(Text(l.lineBottleneckLabel, style: head)),
                    ],
                  ),
                  for (final o in options)
                    TableRow(
                      decoration: o.machines == machines
                          ? BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                            )
                          : null,
                      children: [
                        cell_(
                          Text(
                            '${o.machines}',
                            style: small?.copyWith(
                              fontWeight: o.machines == best
                                  ? FontWeight.bold
                                  : null,
                            ),
                          ),
                          right: false,
                        ),
                        cell_(
                          Text(
                            time(o.cycleTime),
                            key: Key('machineOption_${pos}_${o.machines}'),
                            style: small?.copyWith(
                              fontWeight: o.machines == best
                                  ? FontWeight.bold
                                  : null,
                            ),
                          ),
                        ),
                        cell_(
                          Text(
                            o.sharedAreBottleneck
                                ? l.machinesColumn
                                : slowest!.name,
                            key: Key(
                              'machineOptionBottleneck_${pos}_${o.machines}',
                            ),
                            style: small,
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              if (best != null && slowest != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    l.machinesBest(best, slowest.name),
                    key: Key('machinesBest_$pos'),
                    style: small?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
