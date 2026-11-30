/// 玄参 2026-11-30 iPad 双模拟器回归：**除虫动画中浇水导致虫未清 + 全花园锁死**。
///
/// ## 根因链（已在 garden_page.dart 修复）
///  `_clearPest` 写库成功后 `setState(_busy = true)` 并 `_playCareEffect(pest,
///  onFinished: _onClearAnimated)`；动画期间点花盆仍会走 [_openCareSheet] /
///  `_openPlantSheet`（原无 `_busy` 闸门）→ 浇水返回 water effect →
///  `_playCareEffect` 直接覆盖 `_activeEffect` → 旧 pest spec 的 onFinished 永不
///  被调用 → `_busy` 恒 true、`_suppressTickets` 恒非空 → 虫还在界面、后续点击全被挡。
///
/// ## 守卫口径
///  · 真实 widget 路径①：除虫演出中点有植物盆 → **不得**弹出 [PlantCareCard]；
///  · 真实 widget 路径②：演出中点另一盆的杂草浮标 → 被 `_run` 闸门挡住；演出收尾后
///    票据必须释放（本盆浮标消失），随后另一盆可继续正常清除；
///  · 兜底防御（旧 onFinished 被新 effect 覆盖时结算一次）无法通过 UI 再触发（闸门
///    已封死该并发入口），故用**源码守卫 + 同构最小 StatefulWidget 复刻**覆盖其语义；
///    覆盖边界见测试内注释与交付报告。
library qa_garden_care_concurrency_test;

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodCall, MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';

import 'package:sunflower_time/core/di/providers.dart';
import 'package:sunflower_time/data/local/repositories/in_memory_bloom_reward_repository.dart';
import 'package:sunflower_time/domain/entities/enums.dart';
import 'package:sunflower_time/domain/entities/focus_session.dart';
import 'package:sunflower_time/domain/entities/focus_stats.dart';
import 'package:sunflower_time/domain/entities/plant.dart';
import 'package:sunflower_time/domain/entities/plant_species.dart';
import 'package:sunflower_time/domain/entities/settings.dart';
import 'package:sunflower_time/domain/entities/sunlight_entry.dart';
import 'package:sunflower_time/domain/repositories/focus_repository.dart';
import 'package:sunflower_time/domain/repositories/plant_repository.dart';
import 'package:sunflower_time/domain/repositories/settings_repository.dart';
import 'package:sunflower_time/domain/repositories/sunlight_repository.dart';
import 'package:sunflower_time/domain/services/plant_growth_service.dart';
import 'package:sunflower_time/platform/audio_service.dart';
import 'package:sunflower_time/presentation/child/pages/garden_page.dart';
import 'package:sunflower_time/presentation/child/widgets/care_effect_overlay.dart';
import 'package:sunflower_time/presentation/child/widgets/garden_pot.dart';
import 'package:sunflower_time/presentation/child/widgets/plant_care_sheet.dart';

import '../helpers/no_hit_random.dart';

// ── 假仓储（与 garden_care_repro_test.dart 同口径）─────────────────────────

const PlantSpecies _sunflower = PlantSpecies(
  id: 'species_sunflower',
  name: '向日葵',
  rarity: Rarity.common,
  baseCostHigh: 40,
  baseCostLow: 20,
  growthHoursPerStage: 240,
);

AppSettings _settings() => const AppSettings(
      ageTier: AgeTier.low,
      dailyFocusCap: 90,
      dailyAppCapMinutes: 30,
      restAfterSessions: 2,
      restMinutes: 10,
      taskSunlight: 12,
      poolBudget: 160,
      gardenPotCapacity: 4,
      bgmOn: false,
    );

class _FakeSettingsRepository implements SettingsRepository {
  @override
  Future<AppSettings> getSettings() async => _settings();
  @override
  Future<void> saveSettings(AppSettings s) async {}
}

class _FakeSunlightRepository implements SunlightRepository {
  @override
  Future<double> append(SunlightEntry entry) async => 999.0;
  @override
  Future<double> balance() async => 999.0;
  @override
  Future<double> dayNet(String dayKey) async => 0;
  @override
  Future<double> verifiedRedeemTotal() async => 0;
  @override
  Future<double> netByRefTypeOnDay(String refType, String dayKey) async => 0;
  @override
  Future<double> netByRefTypeInMonth(String refType, String monthKey) async => 0;
  @override
  Future<int> countByRefType(String refType) async => 0;
  @override
  Future<int> countByRefTypeAndRefIdOnDay(
          String refType, String refId, String dayKey) async =>
      0;
  @override
  Future<int> countByRefTypeAndRefIdSince(
          String refType, String refId, DateTime since) async =>
      0;
  @override
  Future<DateTime?> lastTsByRefTypeAndRefId(
          String refType, String refId) async =>
      null;
  @override
  Future<double> earnGrossOnDay(String dayKey) async => 0;
  @override
  Future<double> earnNetOnDay(String dayKey) async => 0;
  @override
  Future<List<SunlightEntry>> all() async => <SunlightEntry>[];
  @override
  Future<SunlightEntry?> latestByRefType(String refType) async => null;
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

class _StoringPlantRepository implements PlantRepository {
  _StoringPlantRepository(this.store);
  final List<Plant> store;
  @override
  Future<List<Plant>> plants() async => List<Plant>.of(store);
  @override
  Future<Plant?> plant(String id) async {
    for (final Plant p in store) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  Future<void> savePlant(Plant plant) async {
    store.removeWhere((Plant p) => p.id == plant.id);
    store.add(plant);
  }

  @override
  Future<void> deletePlant(String id) async =>
      store.removeWhere((Plant p) => p.id == id);
  @override
  Future<List<PlantSpecies>> species() async => <PlantSpecies>[_sunflower];
}

/// pot0：有害虫的活株；pot1：有杂草的活株（时间戳全部相对 now）。
List<Plant> _twoInfestedPots() {
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  Plant one({
    required String id,
    required int potIndex,
    required DateTime? pestAt,
    required DateTime? weedAt,
  }) {
    return Plant(
      id: id,
      speciesId: 'species_sunflower',
      potIndex: potIndex,
      stage: PlantStage.sprout,
      stageStartedAt: now.subtract(const Duration(hours: 2)),
      growthProgress: 0.3,
      growthFactor: 1.0,
      status: PlantStatus.growing,
      plantedAt: now.subtract(const Duration(hours: 2)),
      lastWaterAt: now,
      pestAt: pestAt,
      weedAt: weedAt,
      weedPestRollDay: today,
    );
  }

  return <Plant>[
    one(id: 'p0', potIndex: 0, pestAt: today, weedAt: null),
    one(id: 'p1', potIndex: 1, pestAt: null, weedAt: today),
  ];
}

Widget _host(List<Plant> plants) => ProviderScope(
      overrides: <Override>[
        settingsRepositoryProvider.overrideWithValue(_FakeSettingsRepository()),
        sunlightRepositoryProvider
            .overrideWithValue(_FakeSunlightRepository()),
        focusRepositoryProvider.overrideWithValue(_FakeFocusRepository()),
        plantRepositoryProvider
            .overrideWithValue(_StoringPlantRepository(plants)),
        bloomRewardRepositoryProvider
            .overrideWithValue(InMemoryBloomRewardRepository()),
        plantGrowthServiceProvider.overrideWith((Ref ref) => PlantGrowthService(
              plants: ref.watch(plantRepositoryProvider),
              focus: ref.watch(focusRepositoryProvider),
              ledger: ref.watch(sunlightRepositoryProvider),
              settings: ref.watch(settingsRepositoryProvider),
              bloomRewards: ref.watch(bloomRewardRepositoryProvider),
              weedRandom: NoHitRandom(),
            )),
      ],
      child: const MaterialApp(home: Scaffold(body: GardenPage(embedded: true))),
    );

/// 交替真实异步窗口 + 假时钟推进（与 garden_care_repro_test.dart 同口径）。
Future<void> _drainUntil(
  WidgetTester tester,
  bool Function() ready, {
  int maxRounds = 120,
  int extraRounds = 8,
  Duration realStep = const Duration(milliseconds: 20),
  Duration fakeStep = const Duration(milliseconds: 100),
}) async {
  for (int i = 0; i < maxRounds; i++) {
    if (ready()) break;
    await tester.runAsync(() => Future<void>.delayed(realStep));
    await tester.pump(fakeStep);
  }
  for (int i = 0; i < extraRounds; i++) {
    await tester.pump(fakeStep);
  }
}

Finder get _pestFloat => find.bySemanticsLabel(RegExp('有害虫'));
Finder get _weedFloat => find.bySemanticsLabel(RegExp('有杂草'));

// ── 兜底语义的同构最小复刻 ─────────────────────────────────────────────────
// 生产 UI 已用 `_busy` 闸门封死「演出中点花盆 → 新 effect 覆盖旧 spec」这条入口，
// 所以覆盖分支在真实 widget 测试里不可达。这里用与生产 `_playCareEffect` /
// Stack.onComplete **同构**的单槽状态机钉住语义：旧 onFinished 恰好结算一次、
// 新 spec 生效且自己的回调留到它自己的 onComplete。
class _EffectSlot {
  _EffectSlot({this.onFinished});
  final VoidCallback? onFinished;
}

class _EffectSlotHost extends StatefulWidget {
  const _EffectSlotHost({super.key, required this.log});
  final List<String> log;
  @override
  State<_EffectSlotHost> createState() => _EffectSlotHostState();
}

class _EffectSlotHostState extends State<_EffectSlotHost> {
  _EffectSlot? _active;
  _EffectSlot? get active => _active;

  /// 同构 `_playCareEffect`：覆盖前摘旧回调，setState 之后调用。
  void replace(_EffectSlot next) {
    final VoidCallback? superseded = _active?.onFinished;
    setState(() => _active = next);
    if (superseded != null) superseded();
  }

  /// 同构根 Stack 的 CareEffectOverlay.onComplete：取当前 spec 回调，置 null 后调用。
  void complete() {
    final VoidCallback? finished = _active?.onFinished;
    setState(() => _active = null);
    if (finished != null) finished();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

// ── 假 just_audio 平台（项目既有注入钩子，避免 MissingPluginException）──────
// GardenPage 的音效直接走 AudioService.instance → overrideWithValue 无效，
// 必须打 JustAudioPlatform.instance（口径同 qa_independent_round2_ui_test.dart）。
class _FakePlayer extends AudioPlayerPlatform {
  _FakePlayer(super.id);
  final StreamController<PlaybackEventMessage> _events =
      StreamController<PlaybackEventMessage>.broadcast();

  @override
  Stream<PlaybackEventMessage> get playbackEventMessageStream => _events.stream;
  @override
  Future<LoadResponse> load(LoadRequest request) async =>
      LoadResponse(duration: const Duration(seconds: 4));
  @override
  Future<PlayResponse> play(PlayRequest request) async => PlayResponse();
  @override
  Future<PauseResponse> pause(PauseRequest request) async => PauseResponse();
  @override
  Future<SeekResponse> seek(SeekRequest request) async => SeekResponse();
  @override
  Future<SetVolumeResponse> setVolume(SetVolumeRequest request) async =>
      SetVolumeResponse();
  @override
  Future<SetSpeedResponse> setSpeed(SetSpeedRequest request) async =>
      SetSpeedResponse();
  @override
  Future<SetPitchResponse> setPitch(SetPitchRequest request) async =>
      SetPitchResponse();
  @override
  Future<SetSkipSilenceResponse> setSkipSilence(
          SetSkipSilenceRequest request) async =>
      SetSkipSilenceResponse();
  @override
  Future<SetLoopModeResponse> setLoopMode(SetLoopModeRequest request) async =>
      SetLoopModeResponse();
  @override
  Future<SetShuffleModeResponse> setShuffleMode(
          SetShuffleModeRequest request) async =>
      SetShuffleModeResponse();
  @override
  Future<SetShuffleOrderResponse> setShuffleOrder(
          SetShuffleOrderRequest request) async =>
      SetShuffleOrderResponse();
  @override
  Future<SetAutomaticallyWaitsToMinimizeStallingResponse>
      setAutomaticallyWaitsToMinimizeStalling(
              SetAutomaticallyWaitsToMinimizeStallingRequest request) async =>
          SetAutomaticallyWaitsToMinimizeStallingResponse();
  @override
  Future<SetCanUseNetworkResourcesForLiveStreamingWhilePausedResponse>
      setCanUseNetworkResourcesForLiveStreamingWhilePaused(
              SetCanUseNetworkResourcesForLiveStreamingWhilePausedRequest
                  request) async =>
          SetCanUseNetworkResourcesForLiveStreamingWhilePausedResponse();
  @override
  Future<SetPreferredPeakBitRateResponse> setPreferredPeakBitRate(
          SetPreferredPeakBitRateRequest request) async =>
      SetPreferredPeakBitRateResponse();
  @override
  Future<SetAllowsExternalPlaybackResponse> setAllowsExternalPlayback(
          SetAllowsExternalPlaybackRequest request) async =>
      SetAllowsExternalPlaybackResponse();
  @override
  Future<SetAndroidAudioAttributesResponse> setAndroidAudioAttributes(
          SetAndroidAudioAttributesRequest request) async =>
      SetAndroidAudioAttributesResponse();
  @override
  Future<DisposeResponse> dispose(DisposeRequest request) async =>
      DisposeResponse();
}

class _FakeAudioPlatform extends JustAudioPlatform {
  @override
  Future<AudioPlayerPlatform> init(InitRequest request) async =>
      _FakePlayer(request.id);
  @override
  Future<DisposePlayerResponse> disposePlayer(
          DisposePlayerRequest request) async =>
      DisposePlayerResponse.fromMap(<dynamic, dynamic>{});
  @override
  Future<DisposeAllPlayersResponse> disposeAllPlayers(
          DisposeAllPlayersRequest request) async =>
      DisposeAllPlayersResponse.fromMap(<dynamic, dynamic>{});
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => JustAudioPlatform.instance = _FakeAudioPlatform());
  setUp(() {
    // AudioService.instance 跨用例复用：必须复位，否则旧 Zone 的播放器会残留。
    AudioService.instance.resetForTest();
    const MethodChannel pathProvider =
        MethodChannel('plugins.flutter.io/path_provider');
    final Directory tmp =
        Directory.systemTemp.createTempSync('qa_garden_concurrency');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            pathProvider, (MethodCall call) async => tmp.path);
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance
        .defaultBinaryMessenger
        .setMockMethodCallHandler(pathProvider, null));
  });

  group('玄参 2026-11-30 · 除虫动画并发浇水不再锁死花园', () {
    testWidgets('演出中点有植物盆不会打开养护面板（_openCareSheet 闸门）',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_host(_twoInfestedPots()));
      await _drainUntil(
          tester, () => find.byType(GardenPot).evaluate().length >= 2);
      await _drainUntil(tester, () => _pestFloat.evaluate().isNotEmpty);
      expect(_pestFloat, findsOneWidget, reason: '前置：pot0 有害虫浮标');

      await tester.tap(_pestFloat.first);
      // 等 pest 演出真正挂上（此时 _busy = true）。
      await _drainUntil(
          tester, () => find.byType(CareEffectOverlay).evaluate().isNotEmpty);
      expect(find.byType(CareEffectOverlay), findsOneWidget,
          reason: '前置：除虫效果帧正在播放');

      // 🔴 核心：演出期间点花盆（正是用户「去点花盆浇水」的动作）不得弹养护卡。
      // 点花盆左上角空白处（避开浮标/按钮热区），this Flutter 版本的 tap 无 position 参数。
      // 点花盆底部中间：避开木牌帮助热区与害虫浮标，确保落到 GardenPot 的 InkWell。
      final Rect potRect = tester.getRect(find.byType(GardenPot).first);
      await tester.tapAt(Offset(potRect.center.dx, potRect.bottom - 8));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(PlantCareCard), findsNothing,
          reason: '动效期间点花盆必须被 _busy 闸门挡住，不得打开养护面板');
      expect(find.byType(CareEffectOverlay), findsOneWidget,
          reason: '不得因误触浇水而替换掉正在播的 pest 演出');

      // 收尾：票据释放 → 本盆浮标消失（旧 onFinished 正常结算）。
      await _drainUntil(tester, () => _pestFloat.evaluate().isEmpty,
          maxRounds: 120);
      expect(_pestFloat, findsNothing,
          reason: '演出 + 淡出后害虫浮标必须消失（旧 onFinished 若丢失会永久留存）');
      // 收尾：走完 SnackBar（3s）等 fake timer，避免 dispose 时残留 timer 被误报。
      await tester.pump(const Duration(seconds: 6));
      expect(tester.takeException(), isNull);
    });

    testWidgets('演出中另一盆不可清除；票据释放后仍可正常清除（不泄漏刷新）',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      final List<Plant> store = _twoInfestedPots();
      await tester.pumpWidget(_host(store));
      await _drainUntil(
          tester, () => find.byType(GardenPot).evaluate().length >= 2);
      await _drainUntil(
          tester,
          () => _pestFloat.evaluate().isNotEmpty &&
              _weedFloat.evaluate().isNotEmpty);

      // pot0：除虫演出开始（_busy = true + 票据 1 在飞）。
      await tester.tap(_pestFloat.first);
      await _drainUntil(
          tester, () => find.byType(CareEffectOverlay).evaluate().isNotEmpty);

      // 演出中点 pot1 的杂草浮标 → 被 _run 的 _busy 闸门挡住，不写库、不开新票据。
      await tester.tap(_weedFloat.first);
      await tester.pump(const Duration(milliseconds: 150));
      expect(_weedFloat, findsOneWidget,
          reason: '演出期间的第二次清除必须被挡住（pot1 杂草仍在）');
      expect(find.byType(CareEffectOverlay), findsOneWidget,
          reason: '不得叠加第二个效果（旧 spec 被覆盖会泄漏 onFinished）');

      // 等 pot0 收尾：淡出定时器释放自己的票据 → 页面恢复刷新。
      await _drainUntil(tester, () => _pestFloat.evaluate().isEmpty,
          maxRounds: 140);
      expect(_pestFloat, findsNothing, reason: 'pot0 害虫必须真的从界面消失');

      // 🔴 票据若泄漏，下面这次清除的刷新会被永久抑制 → pot1 浮标不消失。
      await _drainUntil(tester, () => _weedFloat.evaluate().isNotEmpty);
      await tester.tap(_weedFloat.first);
      await _drainUntil(tester, () => _weedFloat.evaluate().isEmpty,
          maxRounds: 140);
      expect(_weedFloat, findsNothing,
          reason: '票据释放后其它盆必须还能继续清除（否则 = 全花园锁死）');
      // 同上：把 SnackBar / 飘字的 fake timer 全部走完再退场。
      await tester.pump(const Duration(seconds: 6));
      expect(tester.takeException(), isNull);
    });

    testWidgets('兜底复刻：旧 onFinished 被新 effect 覆盖时恰好结算一次',
        (WidgetTester tester) async {
      final List<String> log = <String>[];
      final GlobalKey<_EffectSlotHostState> key =
          GlobalKey<_EffectSlotHostState>();
      await tester.pumpWidget(MaterialApp(home: _EffectSlotHost(key: key, log: log)));

      // A 进场（无旧 spec → 不结算任何人）。
      key.currentState!.replace(_EffectSlot(onFinished: () => log.add('A')));
      await tester.pump();
      expect(log, isEmpty);

      // B 覆盖 A（旧动画未播完）→ A 必须被补调一次，B 成为当前 spec。
      key.currentState!.replace(_EffectSlot(onFinished: () => log.add('B')));
      await tester.pump();
      expect(log, <String>['A'], reason: '旧 onFinished 必须恰好结算一次');
      expect(key.currentState!.active, isNotNull);
      expect(key.currentState!.active!.onFinished, isNotNull,
          reason: '新 spec 已生效');

      // B 自己的动画正常播完 → B 回调此时才走（不会被上面的兜底提前调）。
      key.currentState!.complete();
      await tester.pump();
      expect(log, <String>['A', 'B']);
      expect(key.currentState!.active, isNull);
    });

    test('源码守卫：两个面板闸门 + effect 覆盖兜底均落地', () {
      const String path = 'lib/presentation/child/pages/garden_page.dart';
      final String src = File(path).readAsStringSync();

      String methodBody(String signature) {
        final int start = src.indexOf(signature);
        expect(start, greaterThan(-1), reason: '找不到方法 $signature');
        final int end = src.indexOf('\n  }\n', start);
        expect(end, greaterThan(start));
        return src.substring(start, end);
      }

      expect(methodBody('Future<void> _openCareSheet('), contains('if (_busy) return;'),
          reason: '有植物盆养护面板必须有 _busy 闸门');
      expect(methodBody('Future<void> _openPlantSheet('), contains('if (_busy) return;'),
          reason: '空盆选种面板必须有 _busy 闸门');

      final String playEffect = methodBody('void _playCareEffect(');
      expect(playEffect, contains('final VoidCallback? superseded = _activeEffect?.onFinished;'),
          reason: '覆盖前必须摘出旧 spec 的 onFinished');
      expect(playEffect, contains('setState(() => _activeEffect = _CareEffectSpec('),
          reason: '新 spec 仍由 setState 落盘');
      expect(playEffect, contains('if (superseded != null) superseded();'),
          reason: 'setState 之后必须补调旧回调（不在 setState 内嵌套）');
    });
  });
}
