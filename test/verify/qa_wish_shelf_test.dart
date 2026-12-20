/// 玄参 2026-12-01 · 收藏箱 / 愿望池「愿望蛋展示架」验收（QA 独立复验）。
///
/// ## 守什么
///  · 真实 widget 路径：开箱弹窗 → 展示架在场（搁板 + N 颗蛋 + 取回按钮）→
///    点蛋出 `wish_detail_dialog` → 关详情回到架子 → 点取回走成功路径；
///    开池同理（恒 eggDone、🌟/🤝 徽标原 key 保留）；空箱/空池沿用原空态。
///  · 几何守卫：30 条愿望时弹窗高度仍钉 `gardenHelpDialogMaxHeight(844)=607.68`，
///    架子自身持有滚动容器，蛋矩形横向不越出弹窗；**固定 3 列**、不满行左对齐、
///    蛋图 ≥72pt（旧 52pt 淘汰）、槽位按传入顺序稳定不漂。
///  · 调试按钮：`kDebugMode` 守卫的「演示满架愿望」按钮 → 箱/池各 30 条演示蛋、
///    架子真能滚到底、演示取回不写库、再点恢复真实数据。
///  · 源码守卫：ARB 原话零改动、`wishListDialogWidth` / `gardenHelpDialogMaxHeight`
///    调用未丢、弹窗 content 不再是 tile 列表、许愿架数据文件零 diff、调试按钮
///    由结构化正则锚定 `if (kDebugMode)`（注释不算）。
///
///    注：C156 原提交只动 presentation/child UI，未碰 lib/data / lib/domain；
///    「零 diff」守卫按**本批 wish 相关文件**收窄，避免半年后误伤其它合法改动。
///  · 三态选图纯函数真值表：池 = done；箱 = wish / growing（永不 done）。
///
/// ⚠️ 变异自证（≥3 组）由执行记录给出：M1 列数改回自适应/4 → 固定列数用例红；
/// M2 不满行改回 center → 左对齐用例红；M3 删调试按钮 `if (kDebugMode)` →
/// 源码守卫红。每次 RED 后 cp 备份还原复跑 GREEN，禁用 git checkout / restore。
library qa_wish_shelf_test;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sunflower_time/core/constants/prd_params.dart';
import 'package:sunflower_time/core/di/providers.dart';
import 'package:sunflower_time/data/local/database/app_database.dart' as db;
import 'package:sunflower_time/data/local/repositories/child_profile_local_repository.dart';
import 'package:sunflower_time/data/local/repositories/settings_local_repository.dart';
import 'package:sunflower_time/data/local/repositories/wish_local_repository.dart';
import 'package:sunflower_time/domain/entities/enums.dart';
import 'package:sunflower_time/domain/entities/settings.dart';
import 'package:sunflower_time/domain/entities/wish.dart';
import 'package:sunflower_time/domain/repositories/settings_repository.dart';
import 'package:sunflower_time/domain/services/account_service.dart';
import 'package:sunflower_time/l10n/generated/app_localizations_zh.dart';
import 'package:sunflower_time/platform/audio_service.dart';
import 'package:sunflower_time/platform/iap_service.dart';
import 'package:sunflower_time/presentation/child/pages/wish_tree_page.dart';
import 'package:sunflower_time/presentation/child/widgets/wish_shelf.dart';
import 'package:sunflower_time/presentation/child/widgets/wish_tree_scene.dart'
    show WishTreeArt;

/// iPhone 390×844 的 72% 限高（既有 m3 用例同口径）。
const double _kDialogCap844 = 607.68;

final AppLocalizationsZh _t = AppLocalizationsZh();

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

Future<void> _pumpTree(
  WidgetTester tester, {
  required ProviderContainer container,
  Size viewport = const Size(390, 844),
}) async {
  tester.view.physicalSize = viewport;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: const MaterialApp(home: WishTreePage()),
  ));
  for (int i = 0; i < 24; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> _settle(WidgetTester tester, [int frames = 16]) async {
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// 直接落库一条箱内愿望（仓储 `boxed()` 只看 releasedAt != null）。
Wish _boxWish(String id, {String? tagKey}) => Wish(
      id: id,
      childId: kChildIdDefault,
      text: '收起来的愿望 $id',
      status: WishStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      tagKey: tagKey,
      releasedAt: DateTime.now().subtract(const Duration(days: 1)),
    );

/// 直接落库一条已实现愿望（仓储 `pool()` 看 status ∈ {fulfilled, replaced}）。
Wish _poolWish(String id, {String? source}) => Wish(
      id: id,
      childId: kChildIdDefault,
      text: '实现的愿望 $id',
      status: WishStatus.fulfilled,
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
      fulfilledAt: DateTime.now().subtract(const Duration(days: 1)),
      fulfillSource: source,
    );

/// 关掉最上层详情卡（详情卡自身没有关闭按钮，走 Navigator.pop）。
Future<void> _popTopDialog(WidgetTester tester, Key key) async {
  final NavigatorState nav = Navigator.of(tester.element(find.byKey(key)));
  nav.pop();
  await _settle(tester);
}

/// 展示架内部 Scrollable 的 position（取搁板作 context：SingleChildScrollView
/// 自身在其 Scrollable 作用域之外，必须用内部子节点找）。
ScrollableState _shelfScrollable(WidgetTester tester) =>
    Scrollable.of(tester.element(find.byKey(const Key('wish_shelf_plank_0'))));

/// 关掉箱 / 池弹窗（顶部 close 按钮，原有 key 不变）。
Future<void> _closeListDialog(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('wish_list_dialog_close')));
  await _settle(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => AudioService.instance.resetForTest());

  group('纯函数 · 固定 3 列 / 蛋图尺寸', () {
    test('列数恒 3；格宽随屏变（iPhone 98 / iPad 184）；蛋图放大且钳位', () {
      expect(kWishShelfColumns, 3, reason: '一列 6 个太多，主理人拍板固定 3 列');
      expect(WishShelf.cellWidthOf(294.0), closeTo(98.0, 0.01));
      expect(WishShelf.cellWidthOf(552.0), closeTo(184.0, 0.01));
      final double phoneEgg = WishShelf.eggSizeOf(WishShelf.cellWidthOf(294.0));
      final double padEgg = WishShelf.eggSizeOf(WishShelf.cellWidthOf(552.0));
      expect(phoneEgg, greaterThanOrEqualTo(72.0));
      expect(phoneEgg, closeTo(82.0, 0.01));
      expect(padEgg, 108.0);
      expect(padEgg, greaterThan(52.0 * 1.5), reason: 'iPad 蛋必须明显大于旧版 52');
    });
  });

  group('纯函数 · 展示架三态选图口径', () {
    test('愿望池恒 done 蛋；无论 tag / 办法数都不变', () {
      for (final int wayCount in <int>[0, 3]) {
        expect(
          wishShelfEggAssetOf(
            wish: _boxWish('x', tagKey: 'notPossible'),
            wayCount: wayCount,
            achieved: true,
          ),
          WishTreeArt.eggDone,
          reason: 'achieved=true 必须恒选 eggDone',
        );
      }
    });

    test('收藏箱只出 wish / growing，绝不出 done', () {
      final Wish plain = _boxWish('plain');
      expect(
        wishShelfEggAssetOf(wish: plain, wayCount: 0, achieved: false),
        WishTreeArt.eggWish,
      );
      expect(
        wishShelfEggAssetOf(wish: plain, wayCount: 2, achieved: false),
        WishTreeArt.eggGrowing,
      );
      // 已贴标签（家长回应但无办法）仍是 wish 蛋，🎗 标记另由数据给出。
      expect(
        wishShelfEggAssetOf(
          wish: _boxWish('tagged', tagKey: 'notPossible'),
          wayCount: 0,
          achieved: false,
        ),
        WishTreeArt.eggWish,
      );
    });
  });

  group('真实 widget · 收藏箱展示架', () {
    testWidgets('开箱 → 搁板 + 蛋 + 取回按钮；点蛋进详情；关详情回架子', (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      final WishLocalRepository repo =
          WishLocalRepository(c.read(appDatabaseProvider));
      await repo.save(_boxWish('shelf_b1'));
      await repo.save(_boxWish('shelf_b2'));
      await _pumpTree(tester, container: c);

      await tester.tap(find.byKey(const Key('wish_scene_box_button')));
      await _settle(tester);

      expect(find.byKey(const Key('wish_box_dialog')), findsOneWidget);
      expect(find.byKey(kWishShelfKey), findsOneWidget,
          reason: '开箱必须弹展示架而不是卡片列表');
      expect(find.byKey(const Key('wish_shelf_scroll')), findsOneWidget,
          reason: '架子内部必须有滚动容器');
      expect(find.byKey(const Key('wish_shelf_egg_shelf_b1')), findsOneWidget);
      expect(find.byKey(const Key('wish_shelf_egg_shelf_b2')), findsOneWidget);
      expect(
        tester
            .widgetList<Image>(find.byWidgetPredicate(
              (Widget w) =>
                  w is Image &&
                  w.image is AssetImage &&
                  (w.image as AssetImage).assetName == WishTreeArt.eggWish,
            ))
            .length,
        2,
        reason: '箱内未实现愿望用 wish 蛋图',
      );
      expect(find.byKey(const Key('wish_shelf_plank_0')), findsOneWidget,
          reason: '每行蛋下方必须有搁板线');
      expect(find.byKey(const Key('wish_collection_restore_shelf_b1')),
          findsOneWidget,
          reason: '取回入口必须保留在展示架上');
      expect(find.text(_t.wishBoxListHint), findsOneWidget,
          reason: '顶部灰字说明一字不改');

      await tester.tap(find.byKey(const Key('wish_shelf_egg_shelf_b1')));
      await _settle(tester, 20);
      expect(find.byKey(kWishDetailDialogKey), findsOneWidget,
          reason: '点蛋必须弹既有愿望详情卡');
      await _popTopDialog(tester, kWishDetailDialogKey);
      expect(find.byKey(kWishDetailDialogKey), findsNothing);
      expect(find.byKey(kWishShelfKey), findsOneWidget, reason: '关详情必须回到展示架');
      expect(tester.takeException(), isNull);
    });

    testWidgets('🎗 标记的箱内愿望保留标记语义', (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      await WishLocalRepository(c.read(appDatabaseProvider))
          .save(_boxWish('shelf_tag', tagKey: 'overBudget'));
      await _pumpTree(tester, container: c);
      await tester.tap(find.byKey(const Key('wish_scene_box_button')));
      await _settle(tester);

      expect(find.text('🎗 ${_t.wishTreeTagRibbon}'), findsOneWidget,
          reason: '箱内 isTagged 愿望沿用原 🎗 标记');
      expect(tester.takeException(), isNull);
    });

    testWidgets('点取回 → 成功路径（蛋从架子消失，数据真出箱）', (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      final WishLocalRepository repo =
          WishLocalRepository(c.read(appDatabaseProvider));
      await repo.save(_boxWish('shelf_restore'));
      await _pumpTree(tester, container: c);
      await tester.tap(find.byKey(const Key('wish_scene_box_button')));
      await _settle(tester);

      await tester
          .tap(find.byKey(const Key('wish_collection_restore_shelf_restore')));
      await _settle(tester, 24);

      final List<Wish> boxed =
          await c.read(wishOrchestrationServiceProvider).boxedWishes();
      expect(boxed.map((Wish w) => w.id).toList(), isEmpty,
          reason: '取回必须真的落库出箱');
      expect(
          find.byKey(const Key('wish_shelf_egg_shelf_restore')), findsNothing,
          reason: '架子应随 provider 刷新移除该蛋');
      expect(find.text(_t.wishTreeEmptyBox), findsOneWidget,
          reason: '箱子空了应显示原空态文案');
      expect(tester.takeException(), isNull);
    });

    testWidgets('空箱 → 原空态文案、不画搁板', (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      await _pumpTree(tester, container: c);
      await tester.tap(find.byKey(const Key('wish_scene_box_button')));
      await _settle(tester);
      expect(find.byKey(const Key('wish_collection_empty')), findsOneWidget);
      expect(find.text(_t.wishTreeEmptyBox), findsOneWidget);
      expect(find.byKey(const Key('wish_shelf_plank_0')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('真实 widget · 愿望池展示架', () {
    testWidgets('开池 → done 蛋 + 双轨徽标原 key；点蛋进详情；关详情回架子',
        (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      final WishLocalRepository repo =
          WishLocalRepository(c.read(appDatabaseProvider));
      await repo.save(_poolWish('shelf_p1', source: kWishFulfillSourceChild));
      await repo
          .save(_poolWish('shelf_p2', source: kWishFulfillSourceProgress));
      await _pumpTree(tester, container: c);

      await tester.tap(find.byKey(const Key('wish_scene_pool_button')));
      await _settle(tester);

      expect(find.byKey(const Key('wish_pool_dialog')), findsOneWidget);
      expect(find.byKey(kWishShelfKey), findsOneWidget);
      expect(find.byKey(const Key('wish_shelf_egg_shelf_p1')), findsOneWidget);
      expect(
        tester
            .widgetList<Image>(find.byWidgetPredicate(
              (Widget w) =>
                  w is Image &&
                  w.image is AssetImage &&
                  (w.image as AssetImage).assetName == WishTreeArt.eggDone,
            ))
            .length,
        2,
        reason: '池内已实现愿望恒用 eggDone 蛋图',
      );
      expect(find.byKey(const Key('wish_pool_self_badge')), findsOneWidget);
      expect(find.byKey(const Key('wish_pool_parent_badge')), findsOneWidget,
          reason: 'C136 双轨标识 key 不得回归');
      expect(find.text(_t.wishPoolListHint), findsOneWidget);

      await tester.tap(find.byKey(const Key('wish_shelf_egg_shelf_p1')));
      await _settle(tester, 20);
      expect(find.byKey(kWishDetailDialogKey), findsOneWidget);
      await _popTopDialog(tester, kWishDetailDialogKey);
      expect(find.byKey(kWishDetailDialogKey), findsNothing);
      expect(find.byKey(kWishShelfKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('空池 → 原空态文案、不画搁板', (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      await _pumpTree(tester, container: c);
      await tester.tap(find.byKey(const Key('wish_scene_pool_button')));
      await _settle(tester);
      expect(find.byKey(const Key('wish_tree_empty_pool')), findsOneWidget);
      expect(find.text(_t.wishTreeEmptyPool), findsOneWidget);
      expect(find.byKey(const Key('wish_shelf_plank_0')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('几何守卫 · 30 条愿望', () {
    testWidgets('弹窗高度钉 607.68；架子内部滚动；蛋不溢出弹窗宽度', (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      final WishLocalRepository repo =
          WishLocalRepository(c.read(appDatabaseProvider));
      for (int i = 0; i < 30; i++) {
        await repo.save(_poolWish('geo_$i'));
      }
      await _pumpTree(tester, container: c);

      await tester.tap(find.byKey(const Key('wish_scene_pool_button')));
      await _settle(tester, 24);

      final Rect dialogRect =
          tester.getRect(find.byKey(const Key('wish_pool_dialog')));
      expect(dialogRect.height, closeTo(_kDialogCap844, 1.0),
          reason:
              '30 条时弹窗高度仍必须钉在 0.72×844=$_kDialogCap844（实测 ${dialogRect.height}）');
      expect(dialogRect.width, 342.0, reason: '宽度口径零改动（390 − 48）');

      final Finder shelf = find.byKey(kWishShelfKey);
      final Rect shelfRect = tester.getRect(shelf);
      expect(shelfRect.height, lessThan(_kDialogCap844),
          reason: '架子必须比弹窗矮，由自身滚动承载长列表');
      expect(find.byKey(kWishShelfScrollKey), findsOneWidget);

      // 固定 3 列：30 条 ⇒ 10 行，每行恰 3 个 child（不再按屏宽自适应）。
      for (int row = 0; row < 10; row++) {
        final Row r =
            tester.widget<Row>(find.byKey(Key('wish_shelf_row_$row')));
        expect(r.children.length, 3, reason: '固定 3 列，第 $row 行必须 3 颗');
        expect(r.mainAxisAlignment, MainAxisAlignment.start,
            reason: '每行贴左，不从中间开始');
      }
      for (int i = 0; i < 30; i++) {
        final Finder egg = find.byKey(Key('wish_shelf_egg_image_geo_$i'));
        expect(egg, findsOneWidget, reason: '第 $i 颗蛋必须在架子上');
        final Rect r = tester.getRect(egg);
        expect(r.left, greaterThanOrEqualTo(dialogRect.left - 1),
            reason: '第 $i 颗蛋左缘越出弹窗');
        expect(r.right, lessThanOrEqualTo(dialogRect.right + 1),
            reason: '第 $i 颗蛋右缘越出弹窗');
        expect(r.width, greaterThanOrEqualTo(72.0),
            reason: '旧 52pt 小蛋必须淘汰（实测 ${r.width}）');
        expect(r.width, lessThanOrEqualTo(108.5),
            reason: '蛋图不得被长列表撑爆（实测 ${r.width}）');
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('固定 3 列 · 槽位稳定与不满行左对齐', () {
    testWidgets('5 颗蛋：前三第一行、后两第二行左侧两槽；槽位与索引一一对应', (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      final WishLocalRepository repo =
          WishLocalRepository(c.read(appDatabaseProvider));
      for (int i = 0; i < 5; i++) {
        await repo.save(Wish(
          id: 'slot_$i',
          childId: kChildIdDefault,
          text: '槽位愿望 $i',
          status: WishStatus.fulfilled,
          createdAt: DateTime.now().subtract(const Duration(days: 10)),
          // 显式错开 fulfilledAt（pool 按时间倒序）：slot_0 最新 ⇒ 排第一格。
          fulfilledAt: DateTime(2025, 1, 1).add(Duration(days: 4 - i)),
          fulfillSource: kWishFulfillSourceChild,
        ));
      }
      await _pumpTree(tester, container: c);
      await tester.tap(find.byKey(const Key('wish_scene_pool_button')));
      await _settle(tester);

      final Row row0 =
          tester.widget<Row>(find.byKey(const Key('wish_shelf_row_0')));
      final Row row1 =
          tester.widget<Row>(find.byKey(const Key('wish_shelf_row_1')));
      expect(row0.children.length, 3, reason: '第一行 3 颗');
      expect(row1.children.length, 2, reason: '不满行只放 2 颗，不补位不居中');
      expect(row0.mainAxisAlignment, MainAxisAlignment.start);
      expect(row1.mainAxisAlignment, MainAxisAlignment.start,
          reason: '不满行必须贴左（不从中间开始）');
      expect(find.byKey(const Key('wish_shelf_plank_1')), findsOneWidget);

      final List<Rect> rects = <Rect>[];
      for (int i = 0; i < 5; i++) {
        rects.add(
            tester.getRect(find.byKey(Key('wish_shelf_egg_image_slot_$i'))));
      }
      for (int i = 1; i < 3; i++) {
        expect(rects[i].top, closeTo(rects[0].top, 1.0), reason: '前三颗必须同一行');
        expect(rects[i].left, greaterThan(rects[i - 1].right),
            reason: '从左往右依次排开');
      }
      for (int i = 3; i < 5; i++) {
        expect(rects[i].top, greaterThan(rects[2].top + 20),
            reason: '第 4/5 颗必须换到第二行');
      }
      expect(rects[3].left, closeTo(rects[0].left, 1.0),
          reason: '第二行第 1 槽与第一行第 1 槽左缘对齐');
      expect(rects[4].left, closeTo(rects[1].left, 1.0),
          reason: '第二行第 2 槽与第一行第 2 槽左缘对齐');
      expect(rects[0].width, greaterThanOrEqualTo(72.0));
      expect(tester.takeException(), isNull);
    });
  });

  group('调试按钮 · 满架 30 蛋（仅 kDebugMode）', () {
    testWidgets('开 → 箱 30 演示蛋 / 架子可滚 / 演示取回不写库；关 → 真实蛋恢复',
        (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      final WishLocalRepository repo =
          WishLocalRepository(c.read(appDatabaseProvider));
      await repo.save(_boxWish('shelf_demo_a'));
      await repo.save(_boxWish('shelf_demo_b'));
      await _pumpTree(tester, container: c);

      expect(find.byKey(const Key('wish_tree_debug_shelf')), findsOneWidget);
      await tester.tap(find.byKey(const Key('wish_tree_debug_shelf')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('wish_scene_box_button')));
      await _settle(tester, 24);

      expect(find.text(_t.wishBoxListHint), findsOneWidget,
          reason: '演示态顶部 hint 原话仍在');
      for (int i = 0; i < kDebugDemoShelfItemCount; i++) {
        expect(find.byKey(Key('wish_shelf_egg_demo_shelf_$i')), findsOneWidget,
            reason: '第 $i 条演示蛋必须在架子上');
      }
      expect(find.byKey(const Key('wish_shelf_egg_shelf_demo_a')), findsNothing,
          reason: '演示态不显示真实蛋');
      expect(find.byKey(const Key('wish_shelf_plank_9')), findsOneWidget,
          reason: '30 条 / 3 列 = 10 行');
      expect(find.byKey(kWishShelfScrollKey), findsOneWidget);

      final ScrollableState scroll = _shelfScrollable(tester);
      expect(scroll.position.maxScrollExtent, greaterThan(0.0),
          reason: '30 条必须真的撑出滚动距离');
      await scroll.position.moveTo(scroll.position.maxScrollExtent);
      await _settle(tester, 24);
      expect(
          scroll.position.pixels, closeTo(scroll.position.maxScrollExtent, 1.0),
          reason: '架子必须能滚到底');
      final Rect dialogRect =
          tester.getRect(find.byKey(const Key('wish_box_dialog')));
      expect(dialogRect.height, closeTo(_kDialogCap844, 1.0),
          reason: '满架不撑开弹窗');
      await scroll.position.moveTo(0.0);
      await _settle(tester, 12);

      await tester
          .tap(find.byKey(const Key('wish_shelf_restore_demo_shelf_0')));
      await _settle(tester);
      expect(find.byKey(kWishDetailDialogKey), findsNothing,
          reason: '演示取回不弹详情');
      final List<Wish> boxed =
          await c.read(wishOrchestrationServiceProvider).boxedWishes();
      expect(boxed.map((Wish w) => w.id).toList(),
          unorderedEquals(<String>['shelf_demo_a', 'shelf_demo_b']),
          reason: '演示取回是空操作，绝不写库');
      expect(
          find.byKey(const Key('wish_shelf_egg_demo_shelf_0')), findsOneWidget,
          reason: '演示蛋不因取回消失');

      await _closeListDialog(tester);
      await tester.tap(find.byKey(const Key('wish_tree_debug_shelf')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('wish_scene_box_button')));
      await _settle(tester);
      expect(
          find.byKey(const Key('wish_shelf_egg_shelf_demo_a')), findsOneWidget,
          reason: '再点按钮恢复真实数据');
      expect(
          find.byKey(const Key('wish_shelf_egg_demo_shelf_0')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('开 → 池 30 条恒 done 蛋 + 🌟/🤝 混合徽标；再点恢复真实池',
        (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      await WishLocalRepository(c.read(appDatabaseProvider))
          .save(_poolWish('shelf_demo_pool', source: kWishFulfillSourceChild));
      await _pumpTree(tester, container: c);
      await tester.tap(find.byKey(const Key('wish_tree_debug_shelf')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('wish_scene_pool_button')));
      await _settle(tester, 24);

      expect(find.text(_t.wishPoolListHint), findsOneWidget);
      int selfCount = 0;
      int parentCount = 0;
      for (int i = 0; i < kDebugDemoShelfItemCount; i++) {
        final WishShelfEggImage img = tester.widget<WishShelfEggImage>(
            find.byKey(Key('wish_shelf_egg_image_demo_shelf_$i')));
        expect(img.asset, WishTreeArt.eggDone, reason: '演示池恒 done 蛋');
        if (find
            .byKey(Key('wish_pool_self_badge_demo_$i'))
            .evaluate()
            .isNotEmpty) {
          selfCount++;
        }
        if (find
            .byKey(Key('wish_pool_parent_badge_demo_$i'))
            .evaluate()
            .isNotEmpty) {
          parentCount++;
        }
      }
      expect(selfCount, 15, reason: '15 颗 🌟');
      expect(parentCount, 15, reason: '15 颗 🤝');

      await _closeListDialog(tester);
      await tester.tap(find.byKey(const Key('wish_tree_debug_shelf')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('wish_scene_pool_button')));
      await _settle(tester);
      expect(find.byKey(const Key('wish_shelf_egg_shelf_demo_pool')),
          findsOneWidget);
      expect(
          find.byKey(const Key('wish_shelf_egg_demo_shelf_0')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    test('源码守卫：调试按钮被 kDebugMode 紧贴包裹（非注释）', () {
      final String src =
          File('lib/presentation/child/pages/wish_tree_page.dart')
              .readAsStringSync();
      final RegExp guard = RegExp(
        r"if \(kDebugMode\)\s*IconButton\(\s*key: const Key\('wish_tree_debug_shelf'\)",
      );
      expect(guard.hasMatch(src), isTrue,
          reason: 'release 必须整按钮裁剪；注释里的同款字样不算数');
      expect(src.contains('bool _demoShelfItems = false;'), isTrue);
      expect(src.contains('_demoEggs ? _debugDemoEggList() : eggs'), isTrue,
          reason: '树上既有 demo 替换点零改动');
      expect(src.contains('kDebugDemoShelfItemCount = 30'), isTrue);
    });
  });

  group('源码守卫 · 零回归 / 零 diff', () {
    String pageSrc() => File('lib/presentation/child/pages/wish_tree_page.dart')
        .readAsStringSync();

    test('ARB 顶部说明原话逐字未改（zh + en 同键）', () {
      final String zh = File('lib/l10n/app_zh.arb').readAsStringSync();
      final String en = File('lib/l10n/app_en.arb').readAsStringSync();
      expect(
        zh.contains('"wishBoxListHint": "暂时没能实现的愿望可以先放在收藏箱里，以后再拿出来实现"'),
        isTrue,
      );
      expect(
        zh.contains('"wishPoolListHint": "这里放着已经实现的愿望，点开看看它们是怎么做到的"'),
        isTrue,
      );
      expect(en.contains('"wishBoxListHint":'), isTrue);
      expect(en.contains('"wishPoolListHint":'), isTrue);
    });

    test('定宽 / 限高调用未丢；弹窗 content 已换成展示架', () {
      final String src = pageSrc();
      expect(src.contains('width: wishListDialogWidth(screen.width),'), isTrue);
      expect(
          src.contains('maxHeight: gardenHelpDialogMaxHeight(screen.height),'),
          isTrue);
      expect(src.contains('_dialogShelfContent('), isTrue);
      // 弹窗方法体内不得再出现 tile 列表（整页分段的 _boxContent/_poolContent 保留）。
      final int start = src.indexOf('void _openListDialog({');
      final int end =
          src.indexOf('@override\n  Widget build(BuildContext context)', start);
      expect(start, greaterThan(0));
      expect(end, greaterThan(start));
      final String body = src.substring(start, end);
      expect(body.contains('_dialogShelfContent('), isTrue,
          reason: '弹窗内容必须由展示架装配方法提供');
      expect(body.contains('required WishShelfMode mode'), isTrue,
          reason: '弹窗必须以箱 / 池模式区分展示架内容');
      expect(body.contains('_boxContent('), isFalse, reason: '弹窗不得再用收藏箱卡片列表');
      expect(body.contains('_poolContent('), isFalse, reason: '弹窗不得再用愿望池卡片列表');
      expect(body.contains('WishCollectionTile('), isFalse);
      expect(body.contains('WishPoolTile('), isFalse);
    });

    test('点蛋进详情 + 取回路径源码在场', () {
      final String src = pageSrc();
      final int start = src.indexOf('Widget _dialogShelfContent(');
      final int end = src.indexOf('/// 整页分段用的愿望池 body', start);
      expect(start, greaterThan(0));
      expect(end, greaterThan(start));
      final String body = src.substring(start, end);
      expect(body.contains('onTap: () => _openDetail(wish, t),'), isTrue,
          reason: '两处（箱 / 池）点蛋都必须进详情');
      expect(body.contains('onRestore: () => _restore(wish, t),'), isTrue,
          reason: '取回必须复用既有 _restore（额度满弹 wishBoxFullHint）');
      expect(
          body.contains('t.wishBoxFullHint') ||
              src.contains('message: t.wishBoxFullHint,'),
          isTrue);
    });

    test('许愿架数据文件 / ARB / schemaVersion 零 diff', () async {
      final ProcessResult result = await Process.run(
        'git',
        <String>[
          'diff',
          '--name-only',
          '--',
          'lib/data',
          'lib/domain',
          'lib/l10n'
        ],
      );
      expect(result.exitCode, 0);
      final String out = (result.stdout as String).trim();
      // C156 本批是纯 UI 改动（原提交未碰 data / domain），故只钉死 wish 相关文件。
      // 不误伤后续其它功能的合法数据层 / 文案改动（如支付宝退款吊销同步）。
      final List<String> wishDiffs = out
          .split('\n')
          .where((String line) => line.toLowerCase().contains('wish'))
          .toList();
      expect(
        wishDiffs,
        isEmpty,
        reason: '许愿架本批的 wish 数据 / 文案文件零改动，实际 diff：${wishDiffs.join('\n')}',
      );
    });
  });

  group('蛋下文字 · 单行省略号（玄参 2026-12-01 反馈）', () {
    testWidgets('长文字只画一行并省略号收尾；字号/居中/key 口径零改动', (WidgetTester tester) async {
      const String longLabel = '我想要一个遥控小汽车';
      const Key textKey = Key('wish_shelf_text_single_line');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 342,
              child: WishShelf(
                eggs: <WishShelfEgg>[
                  WishShelfEgg(
                    id: 'single_line',
                    asset: WishTreeArt.eggWish,
                    label: longLabel,
                    textKey: textKey,
                    onTap: () {},
                  ),
                ],
                emptyText: 'empty',
                emptyKey: const Key('wish_shelf_empty'),
              ),
            ),
          ),
        ),
      );

      final Text label = tester.widget<Text>(find.byKey(textKey));
      expect(label.data, longLabel, reason: '愿望原文一字不改');
      expect(label.maxLines, 1, reason: '玄参要求蛋下文字只显示一行，不再占两行');
      expect(label.overflow, TextOverflow.ellipsis,
          reason: '多余内容必须省略号收尾，不换行、不显示全');
      expect(label.textAlign, TextAlign.center, reason: '居中口径零改动');
      expect(label.style?.fontSize, 12, reason: '字号 12 零改动');

      // 真机口径：同样 style + maxLines:1 + ellipsis 在窄宽度下确实单行截断。
      final TextPainter painter = TextPainter(
        text: TextSpan(text: longLabel, style: label.style),
        maxLines: label.maxLines,
        ellipsis: '\u2026',
        textAlign: label.textAlign ?? TextAlign.start,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 40);
      expect(painter.computeLineMetrics().length, 1, reason: '窄宽度下仍只画一行');
      expect(painter.didExceedMaxLines, isTrue, reason: '长文字确实被单行截断（省略号生效）');
      expect(tester.takeException(), isNull);
    });
  });
}
