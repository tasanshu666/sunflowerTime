/// 花园页 v3 改造的**布局与交互度量测试**（2026-09-24）。
///
/// ## 覆盖范围（对应 v3 四项改动）
///  1. 背景图 `BoxFit.cover` 映射 + 木牌屏幕矩形（纯函数，纯 dart test）；
///  2. 花盆区底界落在背景菜地上沿之上；
///  3. 网格**锁 3 行**（可视高度来自生产纯函数 [gardenGridVisibleHeight]）+
///     **真实 `GardenPage`** 用例断言第 4 行在视口外、滚动条可见、`maxScrollExtent > 0`；
///  4. 加号圆**对齐花盆视觉中心**（圆心 y、外径均按 pot.png 像素 bbox 独立推导）；
///  5. 三类格子底部文案底边对齐 + 五态字色 WCAG 对比度 ≥ 4.5:1；
///  6. 木牌热区可点 / 呼吸动画可关停 / 打开「玩法说明」。
///
/// ## 防自指纪律（QA 复核重点）
///  · 木牌屏幕矩形、加号圆心/外径的**期望值一律独立推导**（源图像素 / bbox 像素），
///    **不得引用被测常量** —— 否则改常量测试不变红，等于没有断言；
///  · 「锁 3 行」必须由**真实页面**覆盖（不能只在测试里复刻算式）。
///
/// ## 其它
///  · 呼吸动画是无限循环 → 涉及 `GardenPage` / `GardenSignHotspot(animate:true)` 处
///    **禁止 `pumpAndSettle`**，改用有界的 `pump(Duration)` 逐帧推进。
library garden_layout_v3_test;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sunflower_time/core/constants/prd_params.dart';
import 'package:sunflower_time/core/di/providers.dart';
import 'package:sunflower_time/data/local/repositories/in_memory_bloom_reward_repository.dart';
import 'package:sunflower_time/domain/entities/entitlement.dart';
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
import 'package:sunflower_time/presentation/child/widgets/garden_background_layout.dart';
import 'package:sunflower_time/presentation/child/widgets/garden_help_sheet.dart';
import 'package:sunflower_time/presentation/child/widgets/garden_pot.dart';
import 'package:sunflower_time/presentation/child/widgets/garden_sign_hotspot.dart';
import 'package:sunflower_time/presentation/shared/quota_notice.dart';

// ───────────────────────────────────────────────────────────────────────────
// 造数据 / 宿主辅助
// ───────────────────────────────────────────────────────────────────────────

/// 造一株测试用植物（字段取最小必需集）。
Plant _plant({
  String id = 'p1',
  int potIndex = 0,
  PlantStage stage = PlantStage.sprout,
  PlantStatus status = PlantStatus.growing,
  double progress = 0.4,
}) {
  final DateTime t = DateTime(2026, 9, 24, 8);
  return Plant(
    id: id,
    speciesId: 'species_sunflower',
    potIndex: potIndex,
    stage: stage,
    stageStartedAt: t,
    growthProgress: progress,
    growthFactor: 1.0,
    status: status,
    plantedAt: t,
  );
}

const PlantSpecies _sunflower = PlantSpecies(
  id: 'species_sunflower',
  name: '向日葵',
  rarity: Rarity.common,
  baseCostHigh: 40,
  baseCostLow: 20,
  growthHoursPerStage: 240,
);

/// 造 [n] 株存活向日葵（potIndex 0..n-1），供「存活株数」相关用例。
List<Plant> _sprouts(int n) =>
    List<Plant>.generate(n, (int i) => _plant(id: 'p$i', potIndex: i));

/// 模拟手机屏（逻辑像素）。
void _setScreen(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

/// 宿主：把某组件放进固定尺寸的盒子里渲染。
Widget _boxed({
  required double width,
  required double height,
  required Widget child,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Center(child: SizedBox(width: width, height: height, child: child)),
    ),
  );
}

/// WCAG 2.x 相对亮度。
double _relativeLuminance(Color c) {
  double lin(double s) =>
      s <= 0.03928 ? s / 12.92 : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b);
}

/// WCAG 2.x 对比度（≥ 4.5:1 为 AA 正文达标）。
double _contrastRatio(Color fg, Color bg) {
  final double a = _relativeLuminance(fg);
  final double b = _relativeLuminance(bg);
  final double hi = math.max(a, b);
  final double lo = math.min(a, b);
  return (hi + 0.05) / (lo + 0.05);
}

/// **独立推导**木牌屏幕矩形：直接用背景源图像素区间 + cover 映射公式算，
/// **不引用**被测常量 [kGardenSignNormalizedRect]（破自指 → 改常量必红）。
///
/// 标定来源：`background.jpg`（2026-11-06 无字版新图，flood-fill 从牌面中心按
/// 亮橙木色连通扩散）牌面 x 96~356 / y 2026~2178（260×152），画布 1408×3104。
/// 🔴 玄参 2026-11-30：热区外扩撤销（旧外扩 x 91~361 / y 1998~2204 作废），
/// 热区 = 牌面矩形。
Rect _expectedSignScreenRect(Size box) {
  const double srcW = 1408, srcH = 3104;
  const double x0 = 96, x1 = 356, y0 = 2026, y1 = 2178;
  final double scale = math.max(box.width / srcW, box.height / srcH);
  final double drawnW = srcW * scale, drawnH = srcH * scale;
  final double ox = (box.width - drawnW) / 2;
  final double oy = (box.height - drawnH) / 2;
  double mapX(double sx) => ox + (sx / srcW) * drawnW;
  double mapY(double sy) => oy + (sy / srcH) * drawnH;
  return Rect.fromLTRB(mapX(x0), mapY(y0), mapX(x1), mapY(y1));
}

// ───────────────────────────────────────────────────────────────────────────
// 真实 GardenPage 宿主的假仓储（参考 test/nav/nav_structure_test.dart 的覆盖手法）
// ───────────────────────────────────────────────────────────────────────────

AppSettings _settingsWithCapacity(int capacity) => AppSettings(
      ageTier: AgeTier.low,
      dailyFocusCap: 90,
      dailyAppCapMinutes: 30,
      restAfterSessions: 2,
      restMinutes: 10,
      taskSunlight: 12,
      poolBudget: 160,
      gardenPotCapacity: capacity,
    );

class _FakeSettingsRepository implements SettingsRepository {
  _FakeSettingsRepository(this.capacity);
  final int capacity;
  @override
  Future<AppSettings> getSettings() async => _settingsWithCapacity(capacity);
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

class _FakePlantRepository implements PlantRepository {
  _FakePlantRepository([this._plants = const <Plant>[]]);
  final List<Plant> _plants;
  @override
  Future<List<Plant>> plants() async => List<Plant>.of(_plants);
  @override
  Future<Plant?> plant(String id) async => null;
  @override
  Future<void> savePlant(Plant plant) async {}
  @override
  Future<void> deletePlant(String id) async {}
  @override
  Future<List<PlantSpecies>> species() async => <PlantSpecies>[_sunflower];
}

/// 渲染**真实** `GardenPage(embedded: true)`，容量由假设置决定。
Widget _realGarden({required int capacity}) => ProviderScope(
      overrides: <Override>[
        // 阶段 4：扩容格 / 花盆容量按档位门控 → 本布局用例按**买断档**渲染，
        // 保留「容量 4 时出现第 5 格（扩容位）」的既有版式场景。
        entitlementProvider.overrideWith((Ref ref) => Entitlement.lifetime()),
        settingsRepositoryProvider
            .overrideWithValue(_FakeSettingsRepository(capacity)),
        sunlightRepositoryProvider.overrideWithValue(_FakeSunlightRepository()),
        focusRepositoryProvider.overrideWithValue(_FakeFocusRepository()),
        plantRepositoryProvider.overrideWithValue(_FakePlantRepository()),
        bloomRewardRepositoryProvider
            .overrideWithValue(InMemoryBloomRewardRepository()),
      ],
      child:
          const MaterialApp(home: Scaffold(body: GardenPage(embedded: true))),
    );

/// 渲染真实 `GardenPage(embedded: true)`，并指定**权益档位**与**植物列表**
///（阶段 4 档位门控 UI 用例专用；[_realGarden] 固定买断档、空植物）。
Widget _realGardenTier({
  required int capacity,
  required EntitlementTier tier,
  List<Plant> plants = const <Plant>[],
}) =>
    ProviderScope(
      overrides: <Override>[
        entitlementProvider.overrideWith((Ref ref) => tier == EntitlementTier.premium
            ? Entitlement.lifetime()
            : Entitlement.free),
        settingsRepositoryProvider
            .overrideWithValue(_FakeSettingsRepository(capacity)),
        sunlightRepositoryProvider.overrideWithValue(_FakeSunlightRepository()),
        focusRepositoryProvider.overrideWithValue(_FakeFocusRepository()),
        plantRepositoryProvider.overrideWithValue(_FakePlantRepository(plants)),
        bloomRewardRepositoryProvider
            .overrideWithValue(InMemoryBloomRewardRepository()),
      ],
      child:
          const MaterialApp(home: Scaffold(body: GardenPage(embedded: true))),
    );

/// 有界帧推进：最多 [maxFrames] 帧、每帧 [step]，直到 [ready] 为真即停。
///
/// 呼吸动画无限循环 → 一律 `pumpAndSettle` 会永不返回；这里用「**条件 + 有界**」推进，
/// 替代「网格出现后额外固定 N 帧」的魔数等待（QA §4：固定帧数既脆弱、又可能变成静默假绿）。
Future<bool> _pumpUntil(
  WidgetTester tester,
  bool Function() ready, {
  int maxFrames = 40,
  Duration step = const Duration(milliseconds: 16),
}) async {
  for (int i = 0; i < maxFrames; i++) {
    if (ready()) return true;
    await tester.pump(step);
  }
  return ready();
}

/// 推进真实花园页：先等网格出现，再等 [settled]（滚动条可见性/可滚性）**收敛**。
///
/// 传入「本用例关心的终态」判据，而非固定帧数；未在 [maxFrames] 帧内收敛则 fail ——
/// 这样异步抖动会**明确报错**而不是被多 pump 几帧悄悄掩盖。
Future<void> _pumpGridUntil(
  WidgetTester tester,
  bool Function() settled, {
  int maxFrames = 40,
}) async {
  final bool appeared = await _pumpUntil(
    tester,
    () => find.byType(EmptyPot).evaluate().isNotEmpty,
    maxFrames: maxFrames,
  );
  expect(appeared, isTrue, reason: '网格未在 $maxFrames 帧内出现（异步数据未就绪？）');
  final bool ok = await _pumpUntil(tester, settled, maxFrames: maxFrames);
  expect(ok, isTrue, reason: '滚动状态未在 $maxFrames 帧内收敛（判据未满足）');
}

/// 当前花园页滚动条是否可见（仅在网格已建好时调用）。
bool _gridThumbVisible(WidgetTester tester) =>
    tester.widget<Scrollbar>(find.byType(Scrollbar)).thumbVisibility ?? false;

/// 取花园页网格的滚动位置。
///
/// 注意：`GardenGrid`（GridView，shrinkWrap + NeverScrollableScrollPhysics）**内部也会建一个
/// `Scrollable`**，故外层 `SingleChildScrollView` 下有两个 `Scrollable` —— 取**第一个**（最外层）
/// 才是花园页接管滚动的那个。
ScrollPosition _gridPosition(WidgetTester tester) => tester
    .state<ScrollableState>(find
        .descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.byType(Scrollable),
        )
        .first)
    .position;

void main() {
  // ── 改动 1：背景映射纯函数 ────────────────────────────────────────────────
  group('gardenCoverRect · BoxFit.cover 映射（纯函数）', () {
    test('容器比图更「宽」（宽满、上下溢出、居中）', () {
      const Size box = Size(1408, 2000); // 与图同宽但更矮 → 宽度铺满
      final Rect r = gardenCoverRect(box);
      const double scale = 1408 / 1408; // = 1
      expect(r.width, closeTo(kGardenBackgroundSize.width * scale, 0.001));
      expect(r.height, closeTo(kGardenBackgroundSize.height * scale, 0.001));
      expect(r.left, closeTo((box.width - r.width) / 2, 0.001));
      expect(r.top, closeTo((box.height - r.height) / 2, 0.001));
      expect(r.top, lessThan(0)); // 上下溢出
      expect(r.size, kGardenBackgroundSize * scale);
    });

    test('容器比图更「高」（高满、左右溢出、居中）', () {
      const Size box = Size(600, 3104); // 与图同高但更窄 → 高度铺满
      final Rect r = gardenCoverRect(box);
      const double scale = 3104 / 3104; // = 1
      expect(r.width, closeTo(kGardenBackgroundSize.width * scale, 0.001));
      expect(r.height, closeTo(kGardenBackgroundSize.height * scale, 0.001));
      expect(r.left, lessThan(0)); // 左右溢出
      expect(r.top, closeTo(0, 0.001));
      expect(r.size, kGardenBackgroundSize * scale);
    });

    test('scale 取 max（不失真、覆盖容器）', () {
      const Size box = Size(720, 1280);
      final Rect r = gardenCoverRect(box);
      const double scale = 720 / 1408; // 0.5114 > 1280/3104 = 0.4124
      expect(scale, greaterThan(1280 / 3104));
      expect(r.width, closeTo(kGardenBackgroundSize.width * scale, 0.001));
      expect(r.height, closeTo(kGardenBackgroundSize.height * scale, 0.001));
      expect(r.width, greaterThanOrEqualTo(box.width - 0.001));
      expect(r.height, greaterThanOrEqualTo(box.height - 0.001));
    });
  });

  // ── 改动 1：花盆区底界 ────────────────────────────────────────────────────
  group('gardenPotAreaBottom · 花盆区底界', () {
    test('360×780：落在容器高 45%~100% 之间，且在图顶部之下', () {
      const Size box = Size(360, 780);
      final double bottom = gardenPotAreaBottom(box);
      expect(bottom, greaterThan(box.height * 0.45));
      expect(bottom, lessThan(box.height));
      expect(bottom, greaterThan(gardenCoverRect(box).top));
    });

    test('比例常量 = 0.64（C48；木牌顶 0.6527 > 0.64，2026-11-30 热区收窄后余量更大）', () {
      expect(kGardenPotAreaBottomFraction, closeTo(0.64, 1e-9));
    });
  });

  // ── 改动 1：网格可视高度纯函数（「锁 3 行」的唯一真源） ─────────────────────
  // C47e（2026-10-09）：行数由 2 放宽到 3（一屏可见 3×3=9 格）——本 group 是
  // 「改行数 → 测试必红」的锚点，改回 2 行必在这里失败。
  group('gardenGridVisibleHeight · 锁 3 行（纯函数）', () {
    test('高屏：等于「三行高度」', () {
      // C48：底界 0.70 → 0.64 后 360×780 的可用高（≈477.5）已装不下三行（≈537），
      // 会走钳制分支 —— 抬高 harness 到 360×900（可用 ≈552 > 537）保住「公式分支」语义。
      // 2026-10-11 画布 1440（cellAspectRatio 0.62→0.55）后三行高 ≈604.4，
      // 360×900 的可用高（≈552）又装不下了 → 再抬到 360×1000（可用 ≈616 > 604.4）。
      final double h = gardenGridVisibleHeight(
        box: const Size(360, 1000),
        gridInnerWidth: 336, // 360 - 12*2
        firstRowTop: 12,
        cellAspectRatio: GardenGrid.cellAspectRatio,
        spacing: 4, // C48：与 GardenGrid.mainAxisSpacing 同步（6 → 4）
        bottomInset: 12,
      );
      const double cellWidth = (336 - 8) / 3;
      const double rowHeight = cellWidth / GardenGrid.cellAspectRatio;
      const double threeRows = rowHeight * 3 + 4 * 2;
      expect(h, closeTo(threeRows, 0.01));
      // 自检：若被改回 2 行，此值必不同（防「改行数不变红」）。
      const double twoRows = rowHeight * 2 + 4;
      expect(h, isNot(closeTo(twoRows, 0.5)));
    });

    test('矮屏：受「花盆区底界 - 顶部 - bottomInset」钳制', () {
      const Size box = Size(360, 400);
      final double h = gardenGridVisibleHeight(
        box: box,
        gridInnerWidth: 336,
        firstRowTop: 12,
        cellAspectRatio: GardenGrid.cellAspectRatio,
        spacing: 4, // C48：与 GardenGrid.mainAxisSpacing 同步
        bottomInset: 12,
      );
      expect(h, closeTo(gardenPotAreaBottom(box) - 12 - 12, 0.01));
    });

    test('统一使用 spacing=4、列数=3（与 GardenGrid 对齐；C48 6 → 4）', () {
      // 用 400×960：可用高（≈614.4）> 三行高度（≈578.4），
      // 才能走到「几何公式」分支而不是被 available 钳制（C48 底界上移后 880 不够高）。
      final double h = gardenGridVisibleHeight(
        box: const Size(400, 960),
        gridInnerWidth: (360 - 44), // 旧测试 harness 宽，仅验证几何一致
        firstRowTop: 0,
        cellAspectRatio: 0.54,
      );
      const double cellWidth = (316 - 8) / 3;
      expect(h, closeTo(cellWidth / 0.54 * 3 + 4 * 2, 0.01));
    });
  });

  // ── 改动 4：木牌屏幕矩形（硬钉真实坐标，独立推导） ─────────────────────────
  group('gardenSignScreenRect · 木牌真实坐标', () {
    test('360×780：屏幕矩形与源图像素区间独立推导一致（容差 ≤ 0.05px）', () {
      const Size box = Size(360, 780);
      final Rect expected = _expectedSignScreenRect(box);
      final Rect actual = gardenSignScreenRect(box);
      expect(actual.left, closeTo(expected.left, 0.05));
      expect(actual.top, closeTo(expected.top, 0.05));
      expect(actual.right, closeTo(expected.right, 0.05));
      expect(actual.bottom, closeTo(expected.bottom, 0.05));
    });

    test('360×780：硬钉实测值（2026-11-30 热区=牌面 24.55 / 511.19 / 91.02 / 550.06）', () {
      const Size box = Size(360, 780);
      final Rect r = gardenSignScreenRect(box);
      expect(r.left, closeTo(24.55, 0.05));
      expect(r.top, closeTo(511.19, 0.05));
      expect(r.right, closeTo(91.02, 0.05));
      expect(r.bottom, closeTo(550.06, 0.05));
      // 牌面 260×152 源像素 → 尺寸 66.48×38.86。
      expect(r.width, closeTo(66.48, 0.05));
      expect(r.height, closeTo(38.86, 0.05));
      // cover 上下裁切证据（origin.dy 为负 → 木牌整体上移）。
      expect(gardenCoverRect(box).top, closeTo(-6.8182, 0.01));
    });

    test('400×880：硬钉实测值 + cover 裁切证据', () {
      const Size box = Size(400, 880);
      final Rect expected = _expectedSignScreenRect(box);
      final Rect r = gardenSignScreenRect(box);
      expect(r.left, closeTo(expected.left, 0.05));
      expect(r.top, closeTo(expected.top, 0.05));
      expect(r.right, closeTo(expected.right, 0.05));
      expect(r.bottom, closeTo(expected.bottom, 0.05));
      // 2026-11-30 热区=牌面：260×152 源像素 → 尺寸 73.86×43.18。
      expect(r.width, closeTo(73.86, 0.2));
      expect(r.height, closeTo(43.18, 0.2));
      expect(gardenCoverRect(box).top, closeTo(-0.9091, 0.01));
    });

    test('🔴 热区矩形必须等于牌面矩形（玄参 2026-11-30 撤销外扩；防外扩回归）', () {
      // 牌面 flood-fill 实测：x 96~356 / y 2026~2178（260×152），画布 1408×3104。
      // 2026-11-06 曾外扩到 x 91~361 / y 1998~2204 凑 44pt 热区，玄参反馈
      // 「热区超出木牌、上方空白也能点」后撤销 —— 任何方向的外扩都会让本条转红。
      const double srcW = 1408, srcH = 3104;
      const double faceLeft = 96 / srcW;
      const double faceTop = 2026 / srcH;
      const double faceRight = 356 / srcW;
      const double faceBottom = 2178 / srcH;
      expect(kGardenSignNormalizedRect.left, closeTo(faceLeft, 1e-6),
          reason: '热区左界必须 = 牌面左界（不得向左外扩）');
      expect(kGardenSignNormalizedRect.top, closeTo(faceTop, 1e-6),
          reason: '热区顶必须 = 牌面顶（不得向上外扩——本次缺陷的直接来源）');
      expect(kGardenSignNormalizedRect.right, closeTo(faceRight, 1e-6),
          reason: '热区右界必须 = 牌面右界（不得向右外扩）');
      expect(kGardenSignNormalizedRect.bottom, closeTo(faceBottom, 1e-6),
          reason: '热区底必须 = 牌面底（不得向下外扩）');
    });

    test('多屏宽下热区宽 ≥ 44 逻辑像素且基本落在容器内（高度以视觉不超出为准）', () {
      // 🔴 玄参 2026-11-30 权衡：热区收窄到牌面矩形后，iPhone 390×844 下牌面高
      // ≈42pt（略低于 44pt 触控指南）——玄参明确要求**以视觉不超出木牌为准**，
      // 故本条只钉宽度下限与容器边界，高度改钉「牌面实测比例」合理区间。
      for (final Size box in <Size>[
        const Size(320, 640),
        const Size(360, 780),
        const Size(390, 844),
        const Size(414, 896),
      ]) {
        final Rect r = gardenSignScreenRect(box);
        expect(r.width, greaterThanOrEqualTo(44), reason: '容器 $box');
        expect(r.height, greaterThanOrEqualTo(30), reason: '容器 $box（矮屏 320×640 ≈34.6pt）');
        expect(r.left, greaterThanOrEqualTo(-1), reason: '容器 $box');
        expect(r.top, greaterThanOrEqualTo(-1), reason: '容器 $box');
        expect(r.right, lessThanOrEqualTo(box.width + 1), reason: '容器 $box');
        expect(r.bottom, lessThanOrEqualTo(box.height + 1), reason: '容器 $box');
        // 热区必须严格贴合牌面比例（260×152 / 1408×3104），防悄悄改尺寸。
        expect(r.height / r.width, closeTo(152 / 260, 0.01), reason: '容器 $box');
      }
      // 玄参提到的两档机型：390×844 ≈42.1pt（略低于 44 指南）、iPad 1032×1376
      // 尺寸更大必然 ≥44。
      final double iphoneH = gardenSignScreenRect(const Size(390, 844)).height;
      expect(iphoneH, closeTo(42.11, 0.2),
          reason: 'iPhone 390×844 牌面高 ≈42pt（玄参拍板接受，低于 44pt 指南）');
      expect(gardenSignScreenRect(const Size(1032, 1376)).height,
          greaterThanOrEqualTo(44));
    });
  });

  // ── 改动 1：真实 GardenPage 锁 3 行 + 区域内滚动（防「测试复刻算式」） ──────
  // C47e（2026-10-09）：行数 2 → 3，故本组锚点由「第 3 行在视口外」上移到
  // 「第 4 行在视口外」——改回 2 行时第 4 行会落进视口，本组必红。
  group('真实 GardenPage · 锁 3 行 + 区域内滚动', () {
    testWidgets('容量 12（12 格，4 行）：第 4 行在视口外 + 滚动条可见 + 可滚',
        (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(_realGarden(capacity: 12));
      // 条件收敛：等「滚动条可见 且 确实可滚」成立即停（替代固定 N 帧）。
      await _pumpGridUntil(
        tester,
        () =>
            _gridThumbVisible(tester) &&
            _gridPosition(tester).maxScrollExtent > 0,
      );

      expect(find.byType(EmptyPot), findsNWidgets(12));

      final Rect viewport = tester.getRect(find.byType(SingleChildScrollView));
      // 前两行（索引 0/3/5）完整在视口内。
      // C48：底界 0.64 上移 + 行高加大后，360×780 下第三行只能露出约 2/3
      //（可用高 ≈477.5 < 三行 ≈536.6），故第三行只断言「至少露出顶部」。
      for (final int i in <int>[0, 3, 5]) {
        final Rect cell = tester.getRect(find.byType(EmptyPot).at(i));
        expect(cell.top, greaterThanOrEqualTo(viewport.top - 0.5));
        expect(cell.bottom, lessThanOrEqualTo(viewport.bottom + 0.5));
      }
      for (final int i in <int>[6, 8]) {
        final Rect cell = tester.getRect(find.byType(EmptyPot).at(i));
        expect(cell.top, greaterThanOrEqualTo(viewport.top - 0.5));
        expect(cell.top, lessThan(viewport.bottom - 0.5),
            reason: '第三行至少部分露出（区域内滚动兄底）');
      }
      // 第 4 行（索引 9）顶边在视口下沿之外 —— 证明确实锁 3 行。
      final Rect row4 = tester.getRect(find.byType(EmptyPot).at(9));
      expect(row4.top, greaterThanOrEqualTo(viewport.bottom - 0.5));

      // 滚动条可见 + 确实可滚。
      expect(
        tester.widget<Scrollbar>(find.byType(Scrollbar)).thumbVisibility,
        isTrue,
      );
      expect(_gridPosition(tester).maxScrollExtent, greaterThan(0));
    });

    testWidgets('容量 4（5 格，2 行内）：不滚动 + 无滚动条', (WidgetTester tester) async {
      // C47e：视口放宽到 3 行后，5 格（2 行）内容更不可能溢出 —— 本用例语义不变。
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(_realGarden(capacity: 4));
      // 条件收敛：等「无滚动条 且 maxScrollExtent 归零」成立即停。
      await _pumpGridUntil(
        tester,
        () =>
            !_gridThumbVisible(tester) &&
            _gridPosition(tester).maxScrollExtent <= 0.5,
      );

      expect(find.byType(EmptyPot), findsNWidgets(4));
      expect(find.byType(ExpandPotSlot), findsOneWidget);
      expect(
        tester.widget<Scrollbar>(find.byType(Scrollbar)).thumbVisibility,
        isFalse,
      );
      expect(_gridPosition(tester).maxScrollExtent, lessThanOrEqualTo(0.5));
    });

    // ── QA N2 缺口：钉住页级 firstRowTop 传入值 ──────────────────────────────
    //
    // 背景：把 `garden_page._buildGardenBody` 里传给纯函数的 `firstRowTop`
    // （应为 `gardenPotAreaBottom(...) - c.maxHeight`）**改成 0** 时，原 360×780 用例
    // 仍全绿 —— 因为 360×780 下 `rowsHeight(三行 518.25，2026-10-09 cellAspect 0.64) < available(525.27)`，行高
    // 本身就小于可用高度，`firstRowTop` 被 `min(...)` 掩盖、传错也不影响结果。
    //
    // 只有**屏高更短**、使 `available < rowsHeight` 时该参数才真正起作用。
    // 选 360×380：可用高度 ≈ 325.27 < 三行 518.25，
    // 而 firstRowTop 传错会带来 +12px 偏差 → 可被 settle 后的像素级断言捕获。
    testWidgets('矮屏 360×380（可摆区比三行更矮）：可视高被「底界−顶部−呼吸间距」钳制，钉住 firstRowTop',
        (WidgetTester tester) async {
      const double w = 360, h = 380;
      _setScreen(tester, w, h);
      await tester.pumpWidget(_realGarden(capacity: 12));
      await _pumpGridUntil(
        tester,
        () =>
            _gridThumbVisible(tester) &&
            _gridPosition(tester).maxScrollExtent > 0,
      );

      expect(find.byType(EmptyPot), findsNWidgets(12));

      // —— 期望值**独立推导**（不引用 garden_page 的私有变量）——
      // 页面 padding 口径（与 garden_page._buildGardenBody 一致的设计常量）：
      //   顶部 padding = 12，底部呼吸间距 bottomInset = 12。
      const double pageTopPad = 12;
      const double bottomInset = 12;
      const Size box = Size(w, h);
      final double expectedViewport =
          gardenPotAreaBottom(box) - pageTopPad - bottomInset;

      // 独立推导「三行高度」（格宽来自 3 列 + 间距 4 + 页面水平 padding 12×2）：
      const double gridInnerWidth = w - pageTopPad * 2; // 336
      const double cellWidth = (gridInnerWidth - 4 * 2) / 3; // 109.33
      final double threeRowsHeight =
          cellWidth / GardenGrid.cellAspectRatio * 3 + 4 * 2; // ≈604.4（0.55）

      // 场景自检：必须「三行高度 > 可用高度」，否则 firstRowTop 依旧被 min() 掩盖，
      // 这条用例就退化回 QA N2 的无效覆盖 —— 显式断言挡住这种「假有效」。
      expect(threeRowsHeight, greaterThan(expectedViewport),
          reason: '所选矮屏必须让三行高度 > 可用高度，测试才有意义');

      final double viewportHeight =
          tester.getRect(find.byType(SingleChildScrollView)).height;

      // 钉死：可视高 == 花盆区底界 − 顶部 − 呼吸间距。
      // 若 firstRowTop 被错传为 0，此值会变为 expectedViewport + 12（≈337.27）→ 必红。
      expect(viewportHeight, closeTo(expectedViewport, 0.05),
          reason: 'firstRowTop 传错会让可视高偏 +12px');
      expect(
          viewportHeight, isNot(closeTo(expectedViewport + pageTopPad, 1.0)));
    });
  });

  // ── 改动 2：加号对齐盆心（期望值按 pot.png 像素 bbox 独立推导） ─────────────
  group('加号格 · 对齐花盆视觉中心', () {
    // pot.png：画布 1200×2000，内容 alpha bbox = (200, 1318, 1001, 2000)。
    // 2026-10-09 画布加宽 1720×2000、2026-10-11 收窄 1440×2000 后，pot.png 在
    // 图片框内**高度绑定** contain 缩放（系数 = artW/1440），故横向占比按
    // **有效显示画布 1440** 折算：盆身显示宽 = 801 × artW/1440；
    // 纵向映射不变（图高恰好填满框高）。
    const double potCanvasW = 1440;
    const double potCanvasH = 2000;
    const double bboxTop = 1318;
    const double bboxBottom = 2000;
    const double bboxLeft = 200;
    const double bboxRight = 1001;
    const double potBodyPx = bboxRight - bboxLeft; // 801
    // 盆心 = 内容 bbox 的纵向中心；盆宽占比 = 盆身宽 / 有效显示画布宽（独立推导）。
    const double expectedCenterYFraction =
        (bboxTop + (bboxBottom - bboxTop) / 2) / potCanvasH; // = 0.8295
    const double expectedWidthFraction = potBodyPx / potCanvasW;
    const double designIconRatio = 0.92; // 设计口径：加号外径 = 盆宽 × 0.92

    test('独立推导自检：盆心比例 = 0.8295、盆宽占比 = 801/1440', () {
      expect(expectedCenterYFraction, closeTo(0.8295, 1e-9));
      expect(expectedWidthFraction, closeTo(801 / 1440, 1e-9));
    });

    testWidgets('圆心落在画框高的 82.95% 处、外径 ≈ 盆宽 × 92%', (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 120,
              height: 260,
              child: ExpandPotSlot(
                cost: 400,
                shortfall: -100,
                busy: false,
                onTap: () {},
              ),
            ),
          ),
        ),
      ));
      await tester.pump();

      final Rect artBox =
          tester.getRect(find.byKey(const Key('expand_pot_artbox')));
      final Rect icon =
          tester.getRect(find.byKey(const Key('expand_pot_icon')));

      // ① 圆心 y = 画框高 × 82.95%（独立推导，误差 ≤ 0.5px）。
      final double expectedCenterY =
          artBox.top + artBox.height * expectedCenterYFraction;
      expect(icon.center.dy, closeTo(expectedCenterY, 0.5));
      // ② 硬钉绝对坐标（本 harness：120×260 顶左对齐；C48 宽比 1.0 →
      //    artH = 116×2000/1440 ≈ 161.11，图顶 = 260-4-32-161.11 ≈ 62.89，
      //    圆心 = 62.89 + 161.11×0.8295 ≈ 196.5；2026-10-11 随画布 1440 重算）。
      expect(icon.center.dy, closeTo(196.5, 1.5));
      // ③ 不是画布正中（防回归成 50%）。
      expect(
        (icon.center.dy - (artBox.top + artBox.height / 2)).abs(),
        greaterThan(5.0),
      );
      // ④ 外径 = 画框宽 × 66.75% × 92%（独立推导，误差 ≤ 0.5px）。
      final double expectedDiameter =
          artBox.width * expectedWidthFraction * designIconRatio;
      expect(icon.width, closeTo(expectedDiameter, 0.5));
      expect(icon.height, closeTo(expectedDiameter, 0.5));
    });
  });

  // ── 改动 3：文案胶囊 + 底边对齐 + 五态对比度 ─────────────────────────────────
  group('底部文案 · 胶囊底 + 三类对齐 + 对比度', () {
    testWidgets('三类格子底部文案底边互差 ≤ 1px（同一行）', (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      const double gridWidth = 360 - 44;
      await tester.pumpWidget(_boxed(
        width: gridWidth,
        height: 300,
        child: GardenGrid(cells: <Widget>[
          GardenPot(
            plant: _plant(status: PlantStatus.bloomed, progress: 1.0),
            species: _sunflower,
            onTap: () {},
            onClearWeed: () {},
            onClearPest: () {},
          ),
          EmptyPot(potIndex: 1, onTap: () {}),
          ExpandPotSlot(
            cost: 400,
            shortfall: -100,
            busy: false,
            onTap: () {},
          ),
        ]),
      ));
      await tester.pumpAndSettle();

      final Rect potLabel =
          tester.getRect(find.byKey(const Key('garden_pot_label')));
      final Rect emptyFooter =
          tester.getRect(find.byKey(const Key('empty_pot_footer')));
      final Rect expandLabel =
          tester.getRect(find.byKey(const Key('expand_pot_label')));

      expect(
          (potLabel.bottom - expandLabel.bottom).abs(), lessThanOrEqualTo(1.0));
      expect(
          (potLabel.bottom - emptyFooter.bottom).abs(), lessThanOrEqualTo(1.0));
    });

    test('五态字色 WCAG 对比度 ≥ 4.5:1（相对胶囊底 composite）', () {
      // 胶囊底 0xE6FFFFFF 压草地上的 composite ≈ rgb(246,247,235)（QA 复算）。
      const Color pillOnGrass = Color(0xFFF6F7EB);
      const Color white = Color(0xFFFFFFFF); // 最坏情况（草地最亮）
      final Map<String, Color> colors = <String, Color>{
        '成长中': Colors.teal.shade800,
        '开花': Colors.green.shade800,
        '枯萎': Colors.deepOrange.shade900,
        '已枯萎': Colors.grey.shade700,
        '加盆·可点': Colors.green.shade800,
        '加盆·还差': Colors.grey.shade700,
      };
      colors.forEach((String name, Color c) {
        expect(_contrastRatio(c, pillOnGrass), greaterThanOrEqualTo(4.5),
            reason: '$name vs composite');
        expect(_contrastRatio(c, white), greaterThanOrEqualTo(4.5),
            reason: '$name vs 纯白');
      });
      // 防回退：旧色 orange.shade900 不达标，必须低于 4.5。
      expect(
          _contrastRatio(Colors.orange.shade900, pillOnGrass), lessThan(4.5));
    });

    testWidgets('不可点态（还差 N）字色 = grey.shade700', (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(_boxed(
        width: (360 - 44) / 3,
        height: 240,
        child: Align(
          alignment: Alignment.topCenter,
          child: ExpandPotSlot(
            cost: 400,
            shortfall: 173,
            busy: false,
            onTap: () {},
          ),
        ),
      ));
      await tester.pump();

      final Text label = tester.widget<Text>(find.text('还差 173☀'));
      expect(label.style?.color, equals(Colors.grey.shade700));
    });

    testWidgets('枯萎态字色 = deepOrange.shade900（不是 orange.shade900）',
        (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(_boxed(
        width: (360 - 44) / 3,
        height: 240,
        child: Align(
          alignment: Alignment.topCenter,
          child: GardenPot(
            plant: _plant(status: PlantStatus.wilting),
            species: _sunflower,
            onTap: () {},
            onClearWeed: () {},
            onClearPest: () {},
          ),
        ),
      ));
      await tester.pump();

      final Text label = tester.widget<Text>(find.text('向日葵 · 快救回'));
      expect(label.style?.color, equals(Colors.deepOrange.shade900));
      expect(label.style?.color, isNot(equals(Colors.orange.shade900)));
    });

    testWidgets('死亡态字色 = grey.shade700', (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(_boxed(
        width: (360 - 44) / 3,
        height: 240,
        child: Align(
          alignment: Alignment.topCenter,
          child: GardenPot(
            plant: _plant(status: PlantStatus.dead),
            species: _sunflower,
            onTap: () {},
            onClearWeed: () {},
            onClearPest: () {},
          ),
        ),
      ));
      await tester.pump();

      final Text label = tester.widget<Text>(find.text('向日葵 · 已枯萎'));
      expect(label.style?.color, equals(Colors.grey.shade700));
    });
  });

  // ── 改动 4：木牌热区 ──────────────────────────────────────────────────────
  group('木牌热区', () {
    testWidgets('animate:false 可点且回调触发（不阻塞 pumpSettle）',
        (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      bool tapped = false;
      await tester.pumpWidget(_boxed(
        width: 100,
        height: 60,
        child: GardenSignHotspot(animate: false, onTap: () => tapped = true),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(GardenSignHotspot));
      expect(tapped, isTrue);
    });

    testWidgets('animate:true 光晕透明度随时间变化（逐帧 pump，不用 settle）',
        (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(_boxed(
        width: 100,
        height: 60,
        child: GardenSignHotspot(animate: true, onTap: () {}),
      ));
      await tester.pump();

      Color glowColor() {
        final Container c =
            tester.widget<Container>(find.byKey(const Key('garden_sign_glow')));
        return (c.decoration! as BoxDecoration).color!;
      }

      final Color c0 = glowColor();
      await tester.pump(const Duration(milliseconds: 500));
      final Color c1 = glowColor();
      await tester.pump(const Duration(milliseconds: 500));
      final Color c2 = glowColor();

      expect(c1 == c0 && c2 == c1, isFalse);
    });
  });

  // ── 改动 4：玩法说明弹窗 ──────────────────────────────────────────────────
  group('玩法说明弹窗', () {
    testWidgets('从木牌热区点开，弹出「玩法说明」并显示容量文案', (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 100,
              height: 60,
              child: Builder(
                builder: (BuildContext ctx) => GardenSignHotspot(
                  animate: false,
                  onTap: () => showModalBottomSheet<void>(
                    context: ctx,
                    showDragHandle: true,
                    builder: (BuildContext _) => const GardenHelpSheet(
                      capacity: 4,
                      expandCost: 160,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ));
      await tester.pump();

      await tester.tap(find.byType(GardenSignHotspot));
      await tester.pumpAndSettle();

      expect(find.text('玩法说明'), findsOneWidget);
      expect(find.text('4 / 12 盆'), findsOneWidget);
      // 缺陷 5：不得再出现对精品植物不成立的「每阶段约 10 天」。
      expect(find.textContaining('10 天'), findsNothing);
    });
  });

  // ── C61 平板适配（2026-10-13 玄参拍板）：真实页面在平板视口下的护栏 ────────────
  //
  // 手机端（360×780 / 390×844）的既有断言在本文件上半部分，**一行未改** ——
  // 这是「手机零回归」的另一半证据（限宽常量在手机侧 min 不生效，派生值逐位相等）。
  group('C61 平板视口 · 真实花园页（限宽居中）', () {
    testWidgets('800×1280：网格净宽钳到 kGardenGridMaxWidth、水平居中、不溢出',
        (WidgetTester tester) async {
      _setScreen(tester, 800, 1280);
      await tester.pumpWidget(_realGarden(capacity: 12));

      final bool appeared = await _pumpUntil(
        tester,
        () => find.byType(GardenGrid).evaluate().isNotEmpty,
      );
      expect(appeared, isTrue, reason: '网格未在限定帧内出现（异步数据未就绪？）');
      await tester.pump();

      expect(tester.takeException(), isNull, reason: '平板视口下不得溢出');

      final Rect grid = tester.getRect(find.byType(GardenGrid));
      expect(grid.width, kGardenGridMaxWidth, reason: '平板网格净宽应钳到上限');
      expect(
        grid.left,
        closeTo(800 - grid.right, 0.01),
        reason: '网格必须水平居中（左右留白相等）',
      );
    });

    testWidgets('800×1280：网格可视高度 ≥ 2 行且下缘余白 < 1 行（C64 新口径）',
        (WidgetTester tester) async {
      _setScreen(tester, 800, 1280);
      await tester.pumpWidget(_realGarden(capacity: 12));

      final bool appeared = await _pumpUntil(
        tester,
        () => find.byType(SingleChildScrollView).evaluate().isNotEmpty,
      );
      expect(appeared, isTrue);
      await tester.pump();

      final double viewport =
          tester.getSize(find.byType(SingleChildScrollView)).height;
      const double spacing = 6; // = garden_page 的 gridSpacing（横向间距 ×2）
      final double cellW = (kGardenGridMaxWidth - spacing * 2) / 3;
      final double rowH = cellW / GardenGrid.cellAspectRatio;
      final double twoRows = rowH * 2 + 4; // GardenGrid.mainAxisSpacing = 4

      // ① 至少一屏看见 2 行 = 6 个默认盆（C64 由 3 行放宽为 2 行，换盆栽放大 30%）。
      expect(
        viewport,
        greaterThanOrEqualTo(twoRows - 0.5),
        reason: '平板下应至少一屏看见 2 行（不满足则应调小 kGardenGridMaxWidth）',
      );
      // ② 反向护栏（玄参 2026-10-13 报的正是这个）：网格下缘余白必须 < 1 行，
      //    否则就是「盆栽只占上半段、下半草地空一大块」。旧值 480 在此视口下必红。
      expect(
        viewport - twoRows,
        lessThan(rowH),
        reason: '网格下缘不得空出一整行草地（否则盆栽显得偏小、草地大片留白）',
      );
    });

    testWidgets('600×960（最小平板档）：同样限宽到上限且不溢出',
        (WidgetTester tester) async {
      _setScreen(tester, 600, 960);
      await tester.pumpWidget(_realGarden(capacity: 12));

      final bool appeared = await _pumpUntil(
        tester,
        () => find.byType(GardenGrid).evaluate().isNotEmpty,
      );
      expect(appeared, isTrue);
      await tester.pump();

      expect(tester.takeException(), isNull);
      // 600 宽下 min(600 − 24, 620) = 576 < 620 → **没到上限**，如实断言。
      expect(
        tester.getRect(find.byType(GardenGrid)).width,
        math.min(600 - 24, kGardenGridMaxWidth),
      );
    });
  });

  // ── 阶段 4 档位门控：孩子端 UI 接线常驻回归保护 ──────────────────────────
  //
  // 此前「free 隐藏一键 FAB / 隐藏扩容格」只在**矩阵层**被覆盖
  //（`featureAllowedFor(oneClickCare, free) == false`），**页面接线无保护** ——
  // 若 `garden_page._showOneClickFab` 或 `_buildCells` 的扩容格条件被改坏，旧测试仍绿。
  // 本组直接渲染真实 `GardenPage`，按档位断言 FAB / 扩容格的**出现与否**。
  group('阶段 4 档位门控 · 孩子端 UI（一键 FAB / 扩容格）', () {
    testWidgets('free + cap4 + 存活 5 株 → 一键 FAB 不出现、扩容格不出现',
        (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(_realGardenTier(
        capacity: 4,
        tier: EntitlementTier.free,
        plants: _sprouts(5),
      ));
      final bool appeared = await _pumpUntil(
        tester,
        () => find.byType(GardenGrid).evaluate().isNotEmpty,
      );
      expect(appeared, isTrue, reason: '网格应在数据就绪后出现');
      await tester.pump();

      expect(find.byType(GardenPot), findsNWidgets(4),
          reason: '4 个盆位被 5 株中的 4 株占据');
      // F166（玄参 2026-10-29 **改判 D4**）：free 档满 4 后不再「什么都不显示」，
      // 而是渲染一格**锁定加盆格**作为「花园还能更大」的提示。
      // 「仍然不可扩容」由 `unlockable == false` 守住（比查文案强：文案可改，字段不会说谎）。
      expect(find.byType(ExpandPotSlot), findsOneWidget,
          reason: 'free 档满 4 → 渲染锁定加盆格（F166，提示用，非销售）');
      expect(
        tester.widget<ExpandPotSlot>(find.byType(ExpandPotSlot)).unlockable,
        isFalse,
        reason: '锁定态：孩子点了不能扩容',
      );
      expect(find.byIcon(Icons.touch_app), findsNothing,
          reason: 'free 档 D3：隐藏一键操作 FAB（即使存活 ≥4）');
    });

    testWidgets('premium(lifetime) + cap4 + 存活 5 株 → 一键 FAB 出现、扩容格出现',
        (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(_realGardenTier(
        capacity: 4,
        tier: EntitlementTier.premium,
        plants: _sprouts(5),
      ));
      final bool fabShown = await _pumpUntil(
        tester,
        () => find.byIcon(Icons.touch_app).evaluate().isNotEmpty,
      );

      expect(fabShown, isTrue,
          reason: 'premium 档解锁一键操作 → 存活≥4 应出现 FAB');
      expect(find.byType(ExpandPotSlot), findsOneWidget,
          reason: 'premium 档可扩容到 12 → cap4 时出现扩容格');
    });

    testWidgets('free + cap3 → 扩容格出现（免费不退化，仅满 4 才拦）',
        (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(_realGardenTier(
        capacity: 3,
        tier: EntitlementTier.free,
        plants: _sprouts(3),
      ));
      final bool appeared = await _pumpUntil(
        tester,
        () => find.byType(GardenGrid).evaluate().isNotEmpty,
      );
      expect(appeared, isTrue, reason: '网格应在数据就绪后出现');
      await tester.pump();

      expect(find.byType(ExpandPotSlot), findsOneWidget,
          reason: 'free 档 cap3 < 免费上限 4 → 仍可扩容到 4（免费不退化）');
      expect(find.byIcon(Icons.touch_app), findsNothing,
          reason: 'free 档仍隐藏一键 FAB');
    });
  });

  // F135（2026-10-19）：扩容确认卡改版为**统一卡壳**（`child_confirm_card.dart`）后，
  // 文案红线仍必须成立 —— 标题 / 按钮逐字不变，「A 盆 → B 盆」这句容量小结一字不改
  // （PRD 口径，主理人明确要求保留），且取消 = 一分不扣。
  group('F135 扩容确认卡（统一卡壳）', () {
    testWidgets('点扩容格 → 弹卡：标题 / 容量小结 / 按钮文案逐字不变；取消不扩容',
        (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(_realGardenTier(
        capacity: 4,
        tier: EntitlementTier.premium,
        plants: _sprouts(4),
      ));
      final bool appeared = await _pumpUntil(
        tester,
        () => find.byType(ExpandPotSlot).evaluate().isNotEmpty,
      );
      expect(appeared, isTrue, reason: 'premium 档 cap4 → 应出现扩容格');

      await tester.ensureVisible(find.byType(ExpandPotSlot));
      await tester.pump();
      await tester.tap(find.byType(ExpandPotSlot));
      final bool cardShown = await _pumpUntil(
        tester,
        () => find.text('要给花园腾一个花盆吗？').evaluate().isNotEmpty,
      );
      expect(cardShown, isTrue, reason: '点扩容格必须弹确认卡（不能静默）');

      expect(find.text('要给花园腾一个花盆吗？'), findsOneWidget,
          reason: '🔴 标题逐字不变');
      expect(find.text('本次扩容'), findsOneWidget, reason: '本次动作明细行');
      expect(find.text('当前阳光'), findsOneWidget, reason: '参考值明细行（弱化）');
      expect(find.text('花园容量：4 盆 → 5 盆'), findsOneWidget,
          reason: '🔴「A 盆 → B 盆」原文案片段必须保留');
      expect(find.text('确定，扣除'), findsOneWidget, reason: '🔴 按钮逐字不变');
      expect(find.text('取消'), findsOneWidget, reason: '🔴 按钮逐字不变');

      // 取消 → 关卡、不扩容（扩容格仍在 = 容量没变）。
      await tester.tap(find.text('取消'));
      final bool closed = await _pumpUntil(
        tester,
        () => find.text('要给花园腾一个花盆吗？').evaluate().isEmpty,
      );
      expect(closed, isTrue, reason: '点取消必须关卡');
      expect(find.byType(ExpandPotSlot), findsOneWidget,
          reason: '取消 → 分毫不扣、不扩容，扩容格仍在');
    });
  });

  // ── F166（玄参 2026-10-29 **改判 D4**）：免费档「锁定加盆格」────────────────
  //
  // 玄参原话：「免费模式下就只有 4 个花盆，后面也没有可以增加花盆的图标，就给孩子的
  // 印象是只有 4 个花盆、不可以多培养，这样就少了一个多种花盆的驱动力，我觉得应该是
  // 得展现可扩展花盆的图标，但是这个图标仅用于提示、展示使用，不用于孩子操作」。
  //
  // 三条硬线：① 免费满 4 **仍渲染但锁定**（提示）；② 买断满 12（真上限）**不渲染**；
  // ③ 点锁定格**只提示**：不弹确认卡、不出现「解锁全部功能」、不扣阳光。
  group('F166 锁定加盆格', () {
    testWidgets('premium + cap4 → 正常加号格（unlockable=true，不回归）',
        (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(_realGardenTier(
        capacity: 4,
        tier: EntitlementTier.premium,
        plants: _sprouts(4),
      ));
      final bool appeared = await _pumpUntil(
        tester,
        () => find.byType(ExpandPotSlot).evaluate().isNotEmpty,
      );
      expect(appeared, isTrue);

      expect(
        tester.widget<ExpandPotSlot>(find.byType(ExpandPotSlot)).unlockable,
        isTrue,
        reason: '买断档 cap4 < 12 → 正常可扩容格，F166 不得影响它',
      );
      expect(find.byIcon(Icons.add_circle_outline), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsNothing);
    });

    testWidgets('premium + cap12（真上限）→ 一格都不渲染', (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(_realGardenTier(
        capacity: 12,
        tier: EntitlementTier.premium,
        plants: _sprouts(2),
      ));
      final bool appeared = await _pumpUntil(
        tester,
        () => find.byType(GardenGrid).evaluate().isNotEmpty,
      );
      expect(appeared, isTrue, reason: '网格应在数据就绪后出现');
      await tester.pump();

      expect(find.byType(ExpandPotSlot), findsNothing,
          reason: '🔴 买断档 12 盆已是最高档 → 再给「可解锁」提示属误导（玄参拍板）');
    });

    testWidgets('free + cap7（买过会员又降级的老用户）→ 仍渲染锁定格',
        (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(_realGardenTier(
        capacity: 7,
        tier: EntitlementTier.free,
        plants: _sprouts(2),
      ));
      final bool appeared = await _pumpUntil(
        tester,
        () => find.byType(ExpandPotSlot).evaluate().isNotEmpty,
      );
      expect(appeared, isTrue, reason: '超上限也要渲染锁定格（提示仍在）');

      expect(
        tester.widget<ExpandPotSlot>(find.byType(ExpandPotSlot)).unlockable,
        isFalse,
        reason: 'C69：只拦新增、不压已有盆位 —— 已有 7 盆保留，第 8 盆不可加',
      );
      expect(find.byType(GardenPot), findsWidgets, reason: '已有盆位照旧显示');
    });

    testWidgets('🔴 点锁定格 → 只给一句提示：无确认卡、无销售按钮',
        (WidgetTester tester) async {
      _setScreen(tester, 360, 780);
      await tester.pumpWidget(_realGardenTier(
        capacity: 4,
        tier: EntitlementTier.free,
        plants: _sprouts(4),
      ));
      final bool appeared = await _pumpUntil(
        tester,
        () => find.byType(ExpandPotSlot).evaluate().isNotEmpty,
      );
      expect(appeared, isTrue);

      await tester.ensureVisible(find.byType(ExpandPotSlot));
      await tester.pump();
      await tester.tap(find.byType(ExpandPotSlot));
      final bool hintShown = await _pumpUntil(
        tester,
        () => find
            .text('这里还能再种更多花！跟爸爸妈妈说说，请他们帮你解锁更多花盆 🌻')
            .evaluate()
            .isNotEmpty,
      );
      expect(hintShown, isTrue, reason: '点了必须有反馈（本仓纪律：不可点状态必须分因提示）');

      // 🔴 三条「不销售」断言：这才是玄参要的「仅提示、不用于孩子操作」。
      expect(find.text('要给花园腾一个花盆吗？'), findsNothing,
          reason: '不得进入扩容确认卡（那是唯一扣费路径）');
      expect(find.text('解锁全部功能'), findsNothing,
          reason: '孩子端不得出现任何销售按钮（Apple 3.1.1 + 儿童体验）');
      expect(find.text('Unlock All'), findsNothing);
      // 锁图标仍在 = 没有任何状态被点亮。
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);

      // 提示自带 2.8s 自清定时器；用例结束前显式撤掉，否则框架报
      // 「A Timer is still pending after the widget tree was disposed」（F165 同款）。
      hideQuotaNotice();
      await tester.pump();
    });
  });
}
