/// 玄参 2026-11-30 双模拟器回归：**选种卡背面故事全文可读（右侧滑块）**。
///
/// ## 缺陷
/// 手机（zh/en）翻到选种卡背面后，`lore.story` 在第 4 行被 `maxLines: 4 +
/// TextOverflow.ellipsis` 截断，且没有任何滚动手段。用户明确要求：**卡片大小/高度
/// 不变**，在卡片内部右侧加滑块让全文可读。
///
/// ## 守卫口径
///  · 真实 widget 路径：装配 [GardenPage] → 点空盆打开选种弹窗 → 点卡片翻面；
///  · 翻面后断言 [RawScrollbar] + 其内 [SingleChildScrollView] 存在、故事 [Text]
///    无 `maxLines`/无 `overflow`、卡片背面 Container 高度仍 =
///    `kPlantCardHeight * uiScaleOf(context)`；
///  · 滚动控制器能跳到末尾（全文可达）；垂直拖拽滚动**不误触翻面**（仍在背面）；
///  · zh / en 两种 locale 都走一遍（用户反馈两种语言都复现）；
///  · 另加源码守卫：高度那一行逐字未改、背面故事区不再出现 `maxLines: 4`、
///    ScrollController 在 dispose 中释放。
library qa_species_card_back_scroll_test;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sunflower_time/core/di/providers.dart';
import 'package:sunflower_time/core/i18n/app_language.dart';
import 'package:sunflower_time/core/i18n/app_locale_controller.dart';
import 'package:sunflower_time/core/i18n/l10n_scope.dart';
import 'package:sunflower_time/data/local/plant_seed.dart';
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
import 'package:sunflower_time/presentation/child/pages/garden_page.dart';
import 'package:sunflower_time/presentation/child/widgets/garden_pot.dart';
import 'package:sunflower_time/shared/responsive.dart';

// ── 最小假仓储（与 garden_species_card_phone_fit_test.dart 同口径）─────────

class _FakeSettingsRepo implements SettingsRepository {
  @override
  Future<AppSettings> getSettings() async => const AppSettings(
        ageTier: AgeTier.low,
        dailyFocusCap: 90,
        dailyAppCapMinutes: 30,
        restAfterSessions: 2,
        restMinutes: 10,
        taskSunlight: 12,
        poolBudget: 160,
        gardenPotCapacity: 4,
      );
  @override
  Future<void> saveSettings(AppSettings s) async {}
}

class _FakeSunlightRepo implements SunlightRepository {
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

class _FakeFocusRepo implements FocusRepository {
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

class _FakePlantRepo implements PlantRepository {
  @override
  Future<List<Plant>> plants() async => <Plant>[];
  @override
  Future<Plant?> plant(String id) async => null;
  @override
  Future<void> savePlant(Plant plant) async {}
  @override
  Future<void> deletePlant(String id) async {}
  @override
  Future<List<PlantSpecies>> species() async => kSeedPlantSpecies;
}

const Size _kPhone = Size(390, 844);

/// 故事卡（用户截图明确提到 Golden Lotus / Cactus）的渲染名。
const Map<AppLanguage, String> _kTargetName = <AppLanguage, String>{
  AppLanguage.en: 'Golden Lotus',
  AppLanguage.zh: '地涌金莲',
};

/// 有界帧推进（花园页有呼吸动画 → 禁用 pumpAndSettle）。
Future<bool> _pumpUntil(
  WidgetTester tester,
  bool Function() ready, {
  int maxFrames = 120,
  Duration step = const Duration(milliseconds: 16),
}) async {
  for (int i = 0; i < maxFrames; i++) {
    if (ready()) return true;
    await tester.pump(step);
  }
  return ready();
}

/// 装配花园页 → 点空盆打开选种弹窗。
Future<void> _pumpPickPlantDialog(
  WidgetTester tester, {
  required AppLanguage lang,
}) async {
  tester.view.physicalSize =
      Size(_kPhone.width * 3.0, _kPhone.height * 3.0);
  tester.view.devicePixelRatio = 3.0;
  // 玄参真机常开大字号；但 1.3 会触发 61780d4 即已存在的「英文背面头部
  // Column 8px 底部溢出」（干净基线 worktree 实测同一断言，与本批改动无关）。
  // 故按 locale 分流：中文故事短，需 1.3 才溢出（中文头部无此既有问题）；
  // 英文故事长，1.0 已足够溢出，同时绕开既有英文头部红。两档都真走滚动路径。
  tester.platformDispatcher.textScaleFactorTestValue =
      lang == AppLanguage.zh ? 1.3 : 1.0;
  AppLocaleController.init(lang);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  addTearDown(() => AppLocaleController.init(AppLanguage.system));

  final InMemoryBloomRewardRepository bloom = InMemoryBloomRewardRepository();
  await bloom.setPremiumFragmentBalance(20);

  await tester.pumpWidget(ProviderScope(
    overrides: <Override>[
      settingsRepositoryProvider.overrideWithValue(_FakeSettingsRepo()),
      sunlightRepositoryProvider.overrideWithValue(_FakeSunlightRepo()),
      focusRepositoryProvider.overrideWithValue(_FakeFocusRepo()),
      plantRepositoryProvider.overrideWithValue(_FakePlantRepo()),
      bloomRewardRepositoryProvider.overrideWithValue(bloom),
    ],
    child: const MaterialApp(
      home: L10nScope(child: Scaffold(body: GardenPage(embedded: true))),
    ),
  ));

  final bool ready = await _pumpUntil(
    tester,
    () => find.byType(EmptyPot).evaluate().isNotEmpty,
  );
  expect(ready, isTrue, reason: '前置：花园页必须渲染出空花盆');

  await tester.tap(find.byType(EmptyPot).first);
  await _pumpUntil(
    tester,
    () => find.text(_kTargetName[lang]!).evaluate().isNotEmpty,
    maxFrames: 120,
  );
  await tester.pump(const Duration(milliseconds: 200));
}

/// 点目标物种卡正面 → 翻到背面（420ms 动画 + 余量）。
Future<void> _flipToBack(WidgetTester tester, AppLanguage lang) async {
  final Finder name = find.text(_kTargetName[lang]!);
  expect(name, findsOneWidget, reason: '前置：目标物种卡必须在选种弹窗中');
  await tester.ensureVisible(name);
  await tester.pump(const Duration(milliseconds: 100));
  // 名字在卡片顶部，点它落在卡片 GestureDetector 上（避开底部支付按钮）。
  await tester.tap(name);
  for (int i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 80));
  }
  expect(find.byType(RawScrollbar), findsOneWidget,
      reason: '背面必须出现唯一一条 RawScrollbar');
}

/// 背面故事区里的 Text（RawScrollbar → SingleChildScrollView → Text）。
Finder _storyTextFinder() => find.descendant(
      of: find.byType(RawScrollbar),
      matching: find.byType(Text),
    );

/// 背面故事区的 SingleChildScrollView。
Finder _storyScrollerFinder() => find.descendant(
      of: find.byType(RawScrollbar),
      matching: find.byType(SingleChildScrollView),
    );

void main() {
  group('玄参 2026-11-30 · 选种卡背面故事全文可读（手机 390×844）', () {
    for (final AppLanguage lang in <AppLanguage>[
      AppLanguage.zh,
      AppLanguage.en,
    ]) {
      testWidgets('${lang.name}：翻面后有右侧滑块，故事无截断，可滚到末尾',
          (WidgetTester tester) async {
        await _pumpPickPlantDialog(tester, lang: lang);
        await _flipToBack(tester, lang);

        // ① 结构：滚动条 + 滚动视图都在场（不是用 IgnorePointer 假实现）。
        expect(_storyScrollerFinder(), findsOneWidget,
            reason: '故事区必须是 SingleChildScrollView');
        final SingleChildScrollView scroller =
            tester.widget<SingleChildScrollView>(_storyScrollerFinder());
        expect(scroller.controller, isNotNull,
            reason: '滚动控制器必须显式挂到故事区');
        expect(scroller.padding, const EdgeInsets.only(right: 9),
            reason: '右侧留出滑块宽度，文字不被压住');

        // ② 故事全文：无 maxLines / 无 ellipsis，内容超过 4 行截断阈值。
        final Text story = tester.widget<Text>(_storyTextFinder());
        expect(story.maxLines, isNull,
            reason: '故事 [Text] 不得再写 maxLines: 4');
        expect(story.overflow, isNull,
            reason: '故事 [Text] 不得再写 TextOverflow.ellipsis');
        expect(story.data!.length, greaterThan(40),
            reason: '故事必须是全文（原始 ARB 文案远长于 4 行）');

        // ③ 高度不变：背面 Container 仍严格等于 kPlantCardHeight * uiScale。
        final Finder backContainer = find.byWidgetPredicate((Widget w) =>
            w is Container &&
            w.constraints != null &&
            w.constraints!.maxHeight.isFinite &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).color ==
                const Color(0xFFFFF9EC));
        expect(backContainer, findsOneWidget,
            reason: '背面 Container 必须在场（高度守卫锚点）');
        final Container back = tester.widget<Container>(backContainer);
        final double scale = uiScaleOf(tester.element(backContainer));
        // Container 的 height: 构造参数会被收进 tight BoxConstraints。
        expect(back.constraints!.minHeight,
            closeTo(kPlantCardHeight * scale, 0.0001));
        expect(back.constraints!.maxHeight,
            closeTo(kPlantCardHeight * scale, 0.0001),
            reason: '卡片背面高度必须仍是 kPlantCardHeight × uiScaleOf，一个字不改');

        // ④ 滚动可达末尾：控制器 jumpTo 后 offset 落在 maxScrollExtent。
        final ScrollController ctrl = scroller.controller!;
        expect(ctrl.hasClients, isTrue);
        expect(ctrl.position.maxScrollExtent, greaterThan(0),
            reason: '手机档故事必须真的溢出，滑块才有意义');
        ctrl.jumpTo(ctrl.position.maxScrollExtent);
        await tester.pump(const Duration(milliseconds: 100));
        expect(ctrl.offset, closeTo(ctrl.position.maxScrollExtent, 0.5),
            reason: '控制器必须能跳到末尾 → 全文可读');
        // 滚到底后故事仍在树上且仍是全文（没有被省略号替换）。
        expect(tester.widget<Text>(_storyTextFinder()).maxLines, isNull);
      });

      testWidgets('${lang.name}：垂直拖拽滚动不会误触翻面（仍在背面）',
          (WidgetTester tester) async {
        await _pumpPickPlantDialog(tester, lang: lang);
        await _flipToBack(tester, lang);

        // 先回到顶部，再向上拖拽（模拟孩子滑动看后文）。
        final ScrollController ctrl =
            tester.widget<SingleChildScrollView>(_storyScrollerFinder())
                .controller!;
        ctrl.jumpTo(0);
        await tester.pump(const Duration(milliseconds: 50));

        await tester.drag(_storyScrollerFinder(), const Offset(0, -60));
        await tester.pump(const Duration(milliseconds: 150));

        // 故事 Text 只在背面存在 → 它还在 = 拖拽没有被父级 onTap 吞掉翻回正面。
        expect(_storyTextFinder(), findsOneWidget,
            reason: '拖拽滚动后必须仍在背面（不得误触 _toggleFlip）');
        expect(find.byType(RawScrollbar), findsOneWidget,
            reason: '滑块仍在场');
        expect(tester.takeException(), isNull,
            reason: '拖拽滚动不得产生手势/布局异常');
      });
    }

    test('源码守卫：卡片高度行未改 + 故事区无 maxLines:4 + 控制器已释放', () {
      const String path = 'lib/presentation/child/pages/garden_page.dart';
      final String src = File(path).readAsStringSync();

      expect(src, contains('height: kPlantCardHeight * uiScaleOf(context),'),
          reason: '背面 Container 固定高度行必须逐字保留');
      expect(src, contains('_storyScrollCtrl.dispose();'),
          reason: 'ScrollController 必须在 dispose 中释放');

      final int start = src.indexOf('Widget _backFace()');
      expect(start, greaterThan(-1));
      final int end = src.indexOf('\n  }\n', start);
      expect(end, greaterThan(start));
      final String back = src.substring(start, end);
      expect(back, isNot(contains('maxLines: 4')),
          reason: '背面故事不得再有 4 行截断');
      // ⚠️ 只查「故事 Text」那一段：背面头部物种名行原本就有
      // `maxLines: 1 / TextOverflow.ellipsis`（修前既有行为），整段扫描会误报。
      final int storyAt = back.indexOf('lore.story');
      expect(storyAt, greaterThan(-1), reason: '背面故事文案必须在场');
      final int styleAt = back.indexOf('style: const TextStyle(', storyAt);
      expect(styleAt, greaterThan(storyAt));
      final String storyArgs = back.substring(storyAt, styleAt);
      expect(storyArgs, isNot(contains('maxLines')),
          reason: '故事 Text 不得再写 maxLines');
      expect(storyArgs, isNot(contains('overflow')),
          reason: '故事 Text 不得再写 overflow/ellipsis');
      expect(back, contains('RawScrollbar'));
      expect(back, contains('SingleChildScrollView'));
      expect(back, contains('controller: _storyScrollCtrl'));
    });
  });
}
