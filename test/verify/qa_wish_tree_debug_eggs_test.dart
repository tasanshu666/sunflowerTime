/// 玄参 2026-11-30 第五轮 · **树上满树蛋调试演示按钮**（第六轮口径：
/// 演示蛋 10 颗 = `kWishSlotMaxPremium` 收紧后的天花板）。
///
/// ## 玄参原话（装机实测第 5 项没测树上蛋，明确要求）
/// 「你得给我设定一个测试按钮，来进行测试20个蛋的情况」
/// ⇒ `WishTreePage` AppBar 加 debug-only 开关（key `wish_tree_debug_eggs`），
/// 点击 toggle：开启把喂给 `WishTreeScene` 的蛋列表整体替换为 10 颗演示蛋
/// （treeSlot 0~9 升序逐位占满椭圆环槽位表；外圈 4 × eggDone / 中圈 3 ×
/// eggGrowing / 内圈 3 × eggWish；onTap 空实现），关闭恢复真实愿望蛋。
/// 纯 UI 演示层：不写库、不碰 provider / 领域层 / treeSlot 排序。
///
/// ## 本测试钉下的三条硬边界
///  · ① **debug 有按钮、可 toggle**：点开 → 场景恰 10 颗演示蛋（且空树提示
///    不再出现——演示蛋挂满场景，提示会自相矛盾）；再点 → 演示蛋全部消失；
///  · ② **release 无按钮（铁律）**：widget 测试无法改 `kDebugMode`，用
///    **源码守卫**钉死——AppBar actions 内该 IconButton 必须包在
///    `if (kDebugMode)` 条件里（release 构建直接裁剪，绝不出现）；
///  · ③ **ARB 零新增**：演示文案（tooltip「演示满树 10 蛋」/ label「演示蛋 N」）
///    硬编码中文、不入 ARB——取舍：调试件无 l10n 需求，且 release 构建该链路
///    不可达（本仓库 CJK 红线只覆盖 `lib/domain/**` 与指定领域文件，表现层
///    debug-only 文案硬编码不违反任何常驻守卫，见 no_han_in_domain_test）。
library qa_wish_tree_debug_eggs_test;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sunflower_time/core/di/providers.dart';
import 'package:sunflower_time/data/local/database/app_database.dart' as db;
import 'package:sunflower_time/data/local/repositories/child_profile_local_repository.dart';
import 'package:sunflower_time/data/local/repositories/settings_local_repository.dart';
import 'package:sunflower_time/domain/entities/enums.dart';
import 'package:sunflower_time/domain/entities/settings.dart';
import 'package:sunflower_time/domain/repositories/settings_repository.dart';
import 'package:sunflower_time/domain/services/account_service.dart';
import 'package:sunflower_time/platform/audio_service.dart';
import 'package:sunflower_time/platform/iap_service.dart';
import 'package:sunflower_time/presentation/child/pages/wish_tree_page.dart';
import 'package:sunflower_time/presentation/child/widgets/wish_tree_scene.dart';

// ═══════════════════════════════════════════════════════════════════════
// 夹具（照 c136_wish_tree_ui_test 同款真 DI 装配；空库 = 真实蛋 0 颗）
// ═══════════════════════════════════════════════════════════════════════

class _OfflineIap implements IapAdapter {
  @override
  Stream<IapMessage> get messages => const Stream<IapMessage>.empty();
  @override
  Future<bool> isStoreAvailable() async => false;
  @override
  Future<List<IapProduct>> queryProducts(Set<String> ids) async =>
      <IapProduct>[];
  @override
  Future<void> startLifetimePurchase(String id) async {}
  @override
  Future<void> startRestore() async {}
}

/// 静默设置（不改库、不读盘）：只为避免真设置仓储在测试里产生额外异步。
class _QuietSettings implements SettingsRepository {
  @override
  Future<AppSettings> getSettings() async => const AppSettings(
        ageTier: AgeTier.low,
        dailyFocusCap: 90,
        dailyAppCapMinutes: 30,
        restAfterSessions: 2,
        restMinutes: 10,
        taskSunlight: 12,
        poolBudget: 160,
        soundOn: false,
        bgmOn: false,
      );
  @override
  Future<void> saveSettings(AppSettings s) async {}
}

Future<ProviderContainer> _boot() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences sp = await SharedPreferences.getInstance();
  final db.AppDatabase database = db.AppDatabase(NativeDatabase.memory());
  final AccountService account = AccountService(
    children: ChildProfileLocalRepository(database),
    settings: SettingsLocalRepository(database),
    prefs: sp,
  );
  await account.initialize();
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      sharedPreferencesProvider.overrideWithValue(sp),
      appDatabaseProvider.overrideWithValue(database),
      accountServiceProvider.overrideWithValue(account),
      iapServiceProvider.overrideWithValue(IapService(adapter: _OfflineIap())),
      settingsRepositoryProvider.overrideWithValue(_QuietSettings()),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(database.close);
  return container;
}

/// 固定视口后挂真 `WishTreePage`，等异步数据就绪（有界帧，禁 pumpAndSettle）。
Future<void> _pumpTree(
  WidgetTester tester, {
  required ProviderContainer container,
}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: const MaterialApp(home: WishTreePage()),
  ));
  for (int i = 0; i < 24; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// 源码守卫用：actions 槽起始 → 调试按钮 key 之间的片段。
///
/// 该片段内必须出现 `if (kDebugMode)` 且先于 IconButton 的 key——
/// widget 测试无法伪造 release（`kDebugMode` 是编译期常量），故用源码
/// 断言钉死「release 包绝不出现」这条铁律。
String _actionsSegment() {
  final String src = File(
    'lib/presentation/child/pages/wish_tree_page.dart',
  ).readAsStringSync();
  final int actionsIdx = src.indexOf('actions: <Widget>[');
  final int keyIdx = src.indexOf("Key('wish_tree_debug_eggs')");
  expect(actionsIdx, greaterThanOrEqualTo(0),
      reason: 'AppBar actions 槽必须在源码中存在');
  expect(keyIdx, greaterThan(actionsIdx),
      reason: '调试按钮 key 必须在 actions 槽内');
  // 🔴 段必须包含完整 key 文本（QA 复验修正）：否则结构化守卫正则无法
  // 锚定「IconButton 的 key 就是调试按钮」这一事实。
  const String keyLiteral = "Key('wish_tree_debug_eggs')";
  return src.substring(actionsIdx, keyIdx + keyLiteral.length);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => AudioService.instance.resetForTest());

  // ── ② release 无按钮（源码守卫，铁律）──────────────────────────────────
  group('release 铁律 · 源码守卫', () {
    test('调试 IconButton 必须包在 actions 槽内的 if (kDebugMode) 条件里', () {
      final String segment = _actionsSegment();
      // 🔴 QA 复验修正（2026-11-30）：原断言 `segment.contains('if (kDebugMode)')`
      // 会被**注释**里的同名字样满足（QA-M3 变异实测：摘掉 collection-if 后守卫
      // 仍绿——源码里恰好有一行「必须 `if (kDebugMode)` 条件渲染」的注释）。
      // 故改为结构化正则：if (kDebugMode) 必须紧贴 IconButton( 且其 key 是
      // 调试按钮——注释文本不可能匹配该模式。
      final RegExp guardedBtn = RegExp(
        r"if\s*\(kDebugMode\)\s*IconButton\s*\(\s*key:\s*"
        r"const Key\('wish_tree_debug_eggs'\)",
      );
      expect(guardedBtn.hasMatch(segment), isTrue,
          reason: '🔴 wish_tree_debug_eggs 按钮必须由紧贴它的 collection-if '
              '`if (kDebugMode)` 守卫，release 包绝不出现（本 App 已上架）；'
              '守卫与按钮之间不得隔任何语句（注释不算守卫）');
      // kDebugMode 必须先于按钮 key 出现（条件包裹语义，而不是同槽并列）。
      final int gateIdx = segment.indexOf('if (kDebugMode)');
      // 🔴 从 gate 往后找 IconButton：段内更早的 IconButton 是 help 按钮
      // （本就无条件渲染），不算数。
      final int iconIdx = segment.indexOf('IconButton', gateIdx);
      expect(iconIdx, greaterThan(gateIdx),
          reason: 'if (kDebugMode) 必须先于调试 IconButton（即包裹它）');
      // 收集式 if（collection-if）语义：kDebugMode 为 false 时整个按钮
      // （含 key）不进 widget 树。
    });

    test('演示蛋列表替换点也必须受 _demoEggs（仅 debug 可置 true）门控', () {
      final String src = File(
        'lib/presentation/child/pages/wish_tree_page.dart',
      ).readAsStringSync();
      // 唯一替换点：sceneEggs 三元；且 WishTreeScene 的 eggs 入参用 sceneEggs。
      expect(src.contains("_demoEggs ? _debugDemoEggList() : eggs"), isTrue,
          reason: '演示蛋只允许经 _demoEggs 门控整体替换，禁止旁路注入');
      expect(src.contains('eggs: sceneEggs'), isTrue,
          reason: 'WishTreeScene 必须吃 sceneEggs（演示开关生效点）');
      // _demoEggs 恰两个赋值点：① 字段声明 `bool _demoEggs = false`（默认值，
      // release 也走这条）② 调试按钮的 `= !_demoEggs`（release 不可达）。
      // 不存在第三个写点（provider / 持久层不得碰它）。
      final List<RegExpMatch> writes =
          RegExp(r'_demoEggs\s*=\s*[^;]+;').allMatches(src).toList();
      expect(writes, hasLength(2),
          reason: '_demoEggs 只允许「字段声明默认 false」+「调试按钮 toggle」两个写点');
      expect(writes[0].group(0), contains('false'),
          reason: '第一个写点必须是字段声明（regex 从 _demoEggs 起截取，'
              '`bool` 前缀不在匹配内，默认值 false 必在）');
      expect(writes[1].group(0), contains('!_demoEggs'),
          reason: '第二个写点必须是调试按钮的 toggle');
      // ARB 零新增：演示文案不入 ARB（zh/en 双侧确认）。
      final String zh =
          File('lib/l10n/app_zh.arb').readAsStringSync();
      final String en =
          File('lib/l10n/app_en.arb').readAsStringSync();
      expect(zh.contains('演示满树 10 蛋'), isFalse,
          reason: '调试件不入 ARB（zh）');
      expect(en.contains('演示满树 10 蛋'), isFalse,
          reason: '调试件不入 ARB（en）');
      expect(zh.contains('wishDebug'), isFalse,
          reason: '不得新增 wishDebug* 系 ARB key');
    });
  });

  // ── ① debug 有按钮、可 toggle ─────────────────────────────────────────
  testWidgets('① debug 下按钮存在：点开 → 场景恰 10 颗演示蛋、空树提示消失；'
      '再点 → 恢复真实（空树提示回归）', (WidgetTester tester) async {
    final ProviderContainer c = await _boot();
    await _pumpTree(tester, container: c);

    // debug 构建下按钮存在（照 wish_tree_help 同款 AppBar 右上角）。
    final Finder debugBtn = find.byKey(const Key('wish_tree_debug_eggs'));
    expect(debugBtn, findsOneWidget,
        reason: 'kDebugMode 测试构建必须出现调试按钮');
    // 空库 → 真实蛋 0 颗 + 空树提示在场。
    expect(find.byKey(const Key('wish_tree_empty_tree')), findsOneWidget,
        reason: '前置：空库时真实树上无蛋、有空树提示');

    // ── 点开：演示蛋 10 颗逐位上屏 ────────────────────────────────────────
    await tester.tap(debugBtn);
    for (int i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    for (int i = 0; i < 10; i++) {
      expect(find.byKey(Key('wish_card_demo_$i')), findsOneWidget,
          reason: '演示开启后第 $i 颗演示蛋（treeSlot 第 $i 位）必须在场景中');
    }
    expect(find.byKey(const Key('wish_tree_empty_tree')), findsNothing,
        reason: '演示蛋挂满场景 ⇒ 空树提示必须消失（自相矛盾的双 UI 不允许）');
    // 真实蛋不混入（空库本就 0 颗；开关是整体替换，不是追加）。
    expect(tester.takeException(), isNull,
        reason: '10 颗演示蛋圈层布局不得产生任何布局异常');

    // ── 再点：恢复真实（演示蛋全消失、空树提示回归）───────────────────────
    await tester.tap(debugBtn);
    for (int i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    for (int i = 0; i < 10; i++) {
      expect(find.byKey(Key('wish_card_demo_$i')), findsNothing,
          reason: '关闭后第 $i 颗演示蛋必须消失');
    }
    expect(find.byKey(const Key('wish_tree_empty_tree')), findsOneWidget,
        reason: '关闭后恢复真实状态（空库 ⇒ 空树提示回归）');
  });

  // ── 演示蛋 onTap 空实现（widget 级双证：grep 已证 `onTap: () {}` 字面量，
  //    此处点真实场景里的演示蛋，钉死「不弹详情、无副作用」）──────────────
  testWidgets('② 点击演示蛋：不弹详情弹窗、无布局异常（onTap 空实现）',
      (WidgetTester tester) async {
    final ProviderContainer c = await _boot();
    await _pumpTree(tester, container: c);
    await tester.tap(find.byKey(const Key('wish_tree_debug_eggs')));
    for (int i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(find.byKey(const Key('wish_card_demo_0')), findsOneWidget,
        reason: '前置：演示蛋 0 在场景中');

    await tester.tap(find.byKey(const Key('wish_card_demo_0')));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(tester.takeException(), isNull,
        reason: '点击演示蛋不得产生任何异常');
    expect(find.byKey(kWishDetailDialogKey), findsNothing,
        reason: '演示蛋 onTap 为空实现——不得打开愿望详情弹窗');
    expect(find.byType(AlertDialog), findsNothing,
        reason: '也不得弹出任何确认/写库类对话框');
  });

  // ── 演示蛋三态分布（源码守卫 + 槽位表同源直证）────────────────────────
  test('演示蛋三态分布口径：外 4 eggDone / 中 3 eggGrowing / 内 3 eggWish'
      '（与椭圆环圈层容量表外 4 中 3 内 3 逐位对齐）', () {
    // 圈层容量表（与 WishTreeScene.eggRings 同源）。
    final List<int> capacities = <int>[
      for (final EggRingSpec ring in WishTreeScene.eggRings) ring.capacity,
    ];
    expect(capacities, <int>[4, 3, 3],
        reason: '三态分配必须跟随圈层容量表，改动任一侧须同步');
    // 源码里的 switch 分档：蛋 i 落槽位表第 i 槽 ⇒ i<4 外圈 eggDone、
    // 4≤i<7 中圈 eggGrowing、i≥7 内圈 eggWish。
    final String src = File(
      'lib/presentation/child/pages/wish_tree_page.dart',
    ).readAsStringSync();
    final int demoIdx = src.indexOf('_debugDemoEggList');
    expect(demoIdx, greaterThan(0), reason: '演示蛋构建方法必须在源码中');
    final String body = src.substring(demoIdx);
    expect(body.contains('< 4 => WishTreeArt.eggDone'), isTrue,
        reason: '外圈档（i<4）必须 eggDone（达成）');
    expect(body.contains('< 7 => WishTreeArt.eggGrowing'), isTrue,
        reason: '中圈档（4≤i<7）必须 eggGrowing（实现中）');
    expect(body.contains('_ => WishTreeArt.eggWish'), isTrue,
        reason: '内圈档（i≥7）必须 eggWish（许愿）');
    // 档位单调：eggDone 在 eggGrowing 前、eggGrowing 在 eggWish 前。
    expect(body.indexOf('WishTreeArt.eggDone'),
        lessThan(body.indexOf('WishTreeArt.eggGrowing')));
    expect(body.indexOf('WishTreeArt.eggGrowing'),
        lessThan(body.indexOf('WishTreeArt.eggWish')));
    // 计数兜底：演示蛋恰好 10 颗（与 kDebugDemoEggCount 同源字面量）。
    expect(src.contains('static const int kDebugDemoEggCount = 10;'), isTrue,
        reason: '演示蛋数量常量必须 = 10（kWishSlotMaxPremium，'
            '玄参 2026-11-30 拍板 5/10）');
  });
}
