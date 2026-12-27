/// 里程碑 4「首株植物开花」回归（累计口径：花谢后 status 回到 growing 仍能达成）。
///
/// 背景：`settle_page._recordMilestones` 原先按瞬时 `status == bloomed` 判定，
/// 若植物已开过花但当前处于花谢后的 growing 态，结算时里程碑不会记录。
/// 修复后与「我的」页「累计开花植物」同口径：`bloomCount >= 1`。
///
/// 沿用 `settle_task_row_test.dart` 的结算页测试台纪律：
/// 拦截资产通道、有界 pump、禁 pumpAndSettle。
library settle_first_bloom_milestone_test;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodCall, MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sunflower_time/core/constants/prd_params.dart';
import 'package:sunflower_time/core/constants/tracking_event_names.dart';
import 'package:sunflower_time/core/di/providers.dart';
import 'package:sunflower_time/domain/entities/enums.dart';
import 'package:sunflower_time/domain/entities/focus_session.dart';
import 'package:sunflower_time/domain/entities/focus_stats.dart';
import 'package:sunflower_time/domain/entities/plant.dart';
import 'package:sunflower_time/domain/entities/plant_species.dart';
import 'package:sunflower_time/domain/entities/settings.dart';
import 'package:sunflower_time/domain/entities/sunlight_entry.dart';
import 'package:sunflower_time/domain/entities/tracking_event.dart';
import 'package:sunflower_time/domain/repositories/focus_repository.dart';
import 'package:sunflower_time/domain/repositories/plant_repository.dart';
import 'package:sunflower_time/domain/repositories/settings_repository.dart';
import 'package:sunflower_time/domain/repositories/sunlight_repository.dart';
import 'package:sunflower_time/domain/repositories/tracking_repository.dart';
import 'package:sunflower_time/domain/services/focus_engine.dart';
import 'package:sunflower_time/domain/services/sunlight_service.dart';
import 'package:sunflower_time/platform/audio_service.dart';
import 'package:sunflower_time/presentation/child/pages/settle_page.dart';

class _FakeTracking implements TrackingRepository {
  final List<TrackingEvent> events = <TrackingEvent>[];

  @override
  Future<void> track(TrackingEvent e) async => events.add(e);

  @override
  Future<List<TrackingEvent>> eventsOfType(TrackingType t) async =>
      events.where((TrackingEvent e) => e.type == t).toList();

  @override
  Future<String> exportJsonl(DateTime from, DateTime to) async => '';
}

class _FakePlants implements PlantRepository {
  _FakePlants(this._plants);

  final List<Plant> _plants;

  @override
  Future<List<Plant>> plants() async => _plants;
  @override
  Future<Plant?> plant(String id) async => null;
  @override
  Future<void> savePlant(Plant plant) async {}
  @override
  Future<void> deletePlant(String id) async {}
  @override
  Future<List<PlantSpecies>> species() async => <PlantSpecies>[];
}

class _FakeFocusRepository implements FocusRepository {
  @override
  Future<void> saveSession(FocusSession session) async {}
  @override
  Future<List<FocusSession>> sessionsOfDay(String dayKey) async =>
      <FocusSession>[];
  @override
  Future<int> countValidFocusDaysLastWeek(DateTime now) async => 0;
  @override
  Future<FocusStats> totalStats() async => const FocusStats(
        totalFocusMinutes: 0,
        totalSessions: 0,
        totalValidDays: 0,
      );
}

class _FakeSunlightRepository implements SunlightRepository {
  @override
  Future<List<SunlightEntry>> all() async => <SunlightEntry>[];
  @override
  Future<SunlightEntry?> latestByRefType(String refType) async => null;
  @override
  Future<double> balance() async => 100;
  @override
  Future<double> append(SunlightEntry entry) async => 100;
  @override
  Future<double> dayNet(String dayKey) async => 0;
  @override
  Future<double> earnGrossOnDay(String dayKey) async => 0;
  @override
  Future<double> earnNetOnDay(String dayKey) async => 0;
  @override
  Future<double> verifiedRedeemTotal() async => 0;
  @override
  Future<double> netByRefTypeOnDay(String refType, String dayKey) async => 0;
  @override
  Future<double> netByRefTypeInMonth(String refType, String monthKey) async =>
      0;
  @override
  Future<int> countByRefTypeAndRefIdOnDay(
          String refType, String refId, String dayKey) async =>
      0;
  @override
  Future<int> countByRefType(String refType) async => 0;
  @override
  Future<int> countByRefTypeAndRefIdSince(
          String refType, String refId, DateTime since) async =>
      0;
  @override
  Future<DateTime?> lastTsByRefTypeAndRefId(
          String refType, String refId) async =>
      null;
}

class _FakeSettingsRepository implements SettingsRepository {
  @override
  Future<AppSettings> getSettings() async => const AppSettings(
        ageTier: AgeTier.high,
        dailyFocusCap: 60,
        dailyAppCapMinutes: 30,
        restAfterSessions: 2,
        restMinutes: 10,
        taskSunlight: 12,
        poolBudget: 400,
      );
  @override
  Future<void> saveSettings(AppSettings s) async {}
}

void _usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  const MethodChannel assets = MethodChannel('flutter/assets');
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    assets,
    (MethodCall call) async => null,
  );
  addTearDown(() => tester.binding.defaultBinaryMessenger
      .setMockMethodCallHandler(assets, null));
}

FocusSettlement _settlement() => const FocusSettlement(
      sessionId: 's-milestone',
      actualFocusMin: 15.33,
      rawS: 15.33,
      net: 15.33,
      balanceAfter: 106,
      todayNet: 15.33,
      plannedMin: 15,
      status: FocusStatus.completed,
      endReason: FocusEndReason.timedOut,
    );

Plant _plant({
  required String id,
  required PlantStatus status,
  required int bloomCount,
}) {
  final DateTime now = DateTime(2026, 12, 20);
  return Plant(
    id: id,
    speciesId: 'species_sunflower',
    potIndex: 0,
    stage: PlantStage.adult,
    stageStartedAt: now,
    growthFactor: 1.0,
    status: status,
    plantedAt: now,
    bloomCount: bloomCount,
  );
}

Future<List<TrackingEvent>> _pumpSettle(
  WidgetTester tester,
  List<Plant> plants,
) async {
  _usePhoneScreen(tester);
  final _FakeTracking tracking = _FakeTracking();
  await tester.pumpWidget(ProviderScope(
    overrides: <Override>[
      trackingRepositoryProvider.overrideWithValue(tracking),
      plantRepositoryProvider.overrideWithValue(_FakePlants(plants)),
      focusRepositoryProvider.overrideWithValue(_FakeFocusRepository()),
      sunlightRepositoryProvider.overrideWithValue(_FakeSunlightRepository()),
      settingsRepositoryProvider.overrideWithValue(_FakeSettingsRepository()),
      audioServiceProvider.overrideWithValue(
        AudioService(playerFactory: () => null),
      ),
    ],
    child: MaterialApp(home: SettlePage(args: SettleArgs(settlement: _settlement()))),
  ));
  for (int i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  return tracking.events;
}

List<TrackingEvent> _firstBloomMilestones(List<TrackingEvent> events) => events
    .where((TrackingEvent e) =>
        e.type == TrackingType.milestone &&
        e.name == TrackingEventNames.milestoneEvent &&
        e.payload['type'] == kMilestoneFirstBloomType)
    .toList();

void main() {
  testWidgets('里程碑 4：曾开花但已花谢（growing + bloomCount ≥ 1）仍达成',
      (tester) async {
    final List<TrackingEvent> events = await _pumpSettle(tester, <Plant>[
      _plant(
          id: 'p_faded',
          status: PlantStatus.growing,
          bloomCount: 2),
    ]);

    expect(_firstBloomMilestones(events), hasLength(1),
        reason: '花谢后 status 回到 growing，但 bloomCount ≥ 1 应触发首株开花里程碑');
  });

  testWidgets('里程碑 4：从未开花（bloomCount == 0）不达成', (tester) async {
    final List<TrackingEvent> events = await _pumpSettle(tester, <Plant>[
      _plant(
          id: 'p_never',
          status: PlantStatus.growing,
          bloomCount: 0),
    ]);

    expect(_firstBloomMilestones(events), isEmpty);
  });
}
