import 'package:cyclescope/core/database.dart';
import 'package:cyclescope/core/providers.dart';
import 'package:cyclescope/core/time_format.dart';
import 'package:cyclescope/group/data/group_repository.dart';
import 'package:cyclescope/group/presentation/group_screen.dart';
import 'package:cyclescope/settings/domain/app_settings.dart';
import 'package:cyclescope/settings/presentation/settings_controller.dart';
import 'package:cyclescope/study/data/study_repository.dart';
import 'package:cyclescope/study/domain/study.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_platform.dart';
import '../../helpers.dart';

void main() {
  late AppDatabase db;
  late int groupId;

  setUp(() async {
    db = await openTestDatabase();
    groupId = await GroupRepository(db)
        .createGroup(name: 'Line', now: DateTime(2026));
  });

  tearDown(() => db.close());

  Future<int> study(WidgetTester tester, String name) async =>
      (await tester.runAsync(() async {
        final id = await StudyRepository(db).createStudy(
          name: name,
          mode: StudyMode.timeStudy,
          steps: ['A'],
          now: DateTime(2026),
        );
        await GroupRepository(db).moveToGroup(id, groupId);
        return id;
      }))!;

  Future<void> pump(WidgetTester tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          initialSettingsProvider.overrideWithValue(
            const AppSettings(defaultUnit: TimeUnit.seconds),
          ),
          ...fakePlatformOverrides(),
        ],
        child: localizedApp(GroupScreen(groupId: groupId)),
      ),
    );
    await settle(tester);
  }

  Future<Study> load(WidgetTester tester, int id) async =>
      (await tester.runAsync(() => StudyRepository(db).getStudy(id)))!;

  Future<void> openNewBuffer(WidgetTester tester, int id) async {
    await tester.tap(find.byKey(Key('groupStudyMenu_$id')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('addBuffer')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('bufferCapacityField')), '20');
    await tester.enterText(find.byKey(const Key('bufferStoreField')), '2');
    await tester.enterText(find.byKey(const Key('bufferRetrieveField')), '3');
  }

  testWidgets('a minimum dwell time is optional', (tester) async {
    await study(tester, 'Saw');
    final press = await study(tester, 'Press');
    await pump(tester);
    await openNewBuffer(tester, press);
    expect(find.byKey(const Key('bufferMinDwellField')), findsOneWidget);
    await tester.tap(find.byKey(const Key('saveBufferButton')));
    await settleUntil(
      tester,
      () => find.byKey(Key('buffer_$press')).evaluate().isNotEmpty,
    );
    final s = await load(tester, press);
    expect(s.hasBuffer, isTrue);
    expect(s.bufferMinDwellMicros, 0);
    // Let the dialog close before looking at the card.
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bufferMinDwellField')), findsNothing);
    expect(find.textContaining('Min. dwell'), findsNothing);
  });

  testWidgets('a minimum dwell time is stored, shown, edited and cleared', (
    tester,
  ) async {
    await study(tester, 'Saw');
    final oven = await study(tester, 'Oven');
    await pump(tester);
    await openNewBuffer(tester, oven);
    await tester.enterText(find.byKey(const Key('bufferMinDwellField')), '600');
    await tester.tap(find.byKey(const Key('saveBufferButton')));
    await settleUntil(
      tester,
      () => find.byKey(Key('buffer_$oven')).evaluate().isNotEmpty,
    );
    expect((await load(tester, oven)).bufferMinDwellMicros, 600000000);
    expect(find.textContaining('Min. dwell 600.00 s'), findsOneWidget);

    // The dialog shows the stored value; clearing it removes the dwell time.
    await tester.tap(find.byKey(Key('buffer_$oven')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('bufferMinDwellField')))
          .controller!
          .text,
      '600',
    );
    await tester.enterText(find.byKey(const Key('bufferMinDwellField')), '');
    await tester.tap(find.byKey(const Key('saveBufferButton')));
    await settleUntil(
      tester,
      () => find.textContaining('Min. dwell').evaluate().isEmpty,
    );
    expect((await load(tester, oven)).bufferMinDwellMicros, 0);
  });

  testWidgets('an invalid minimum dwell time is rejected', (tester) async {
    await study(tester, 'Saw');
    final oven = await study(tester, 'Oven');
    await pump(tester);
    await openNewBuffer(tester, oven);
    await tester.enterText(find.byKey(const Key('bufferMinDwellField')), 'x');
    await tester.tap(find.byKey(const Key('saveBufferButton')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a time greater than 0'), findsOneWidget);
    expect((await load(tester, oven)).hasBuffer, isFalse);
  });
}
