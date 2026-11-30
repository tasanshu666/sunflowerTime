/// 严过关 · 最后迭代独立复验（固定 3 列 + 放大蛋图 + 满架调试按钮）。
///
/// 不复用工程师测试断言，独立钉：
///  1. iPhone / iPad 两档「每行 3 槽」真实 x 坐标与独立公式一致；
///  2. 不满行贴左（首槽 x = 满行首槽 x，非居中）；
///  3. 调试按钮开/关的 icon / 颜色 / tooltip 状态区分；
///  4. 开满架演示不污染树上 _demoEggs（树蛋 key 数量与集合不变）；
///  5. 演示取回空操作（不写库、数据零变）+ 再点关恢复真实数据；
///  6. 结构化源码守卫：剥离注释后 if (kDebugMode) 仍紧贴按钮。
library qa_final_iteration_verify_test;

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

const double _kCap844 = 607.68;
final AppLocalizationsZh _t = AppLocalizationsZh();

class _OfflineIap implements IapAdapter {
  @override
  Stream<IapMessage> get messages => const Stream<IapMessage>.empty();
  @override
  Future<bool> isStoreAvailable() async => false;
  @override
  Future<List<IapProduct>> queryProducts(Set<String> ids) async => <IapProduct>[];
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

Future<void> _settle(WidgetTester tester, [int frames = 20]) async {
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Wish _mountedWish(String id, int slot) => Wish(
      id: id,
      childId: kChildIdDefault,
      text: '树上 $id',
      status: WishStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      treeSlot: slot,
    );

Wish _boxWish(String id) => Wish(
      id: id,
      childId: kChildIdDefault,
      text: '箱中 $id',
      status: WishStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      releasedAt: DateTime.now().subtract(const Duration(days: 1)),
    );

Wish _poolWish(String id, {int dayOffset = 1}) => Wish(
      id: id,
      childId: kChildIdDefault,
      text: '池中 $id',
      status: WishStatus.fulfilled,
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
      fulfilledAt: DateTime(2025, 1, 1).add(Duration(days: dayOffset)),
      fulfillSource: kWishFulfillSourceChild,
    );

/// 树上真实蛋的 key 集合（wish_card_<id>），用于证明满架演示不污染树。
Set<String> _treeEggKeys(WidgetTester tester) => tester
    .widgetList<GestureDetector>(find.byWidgetPredicate((Widget w) {
      if (w is! GestureDetector || w.key is! ValueKey<String>) return false;
      return (w.key! as ValueKey<String>).value.startsWith('wish_card_');
    }))
    .map((GestureDetector g) => (g.key! as ValueKey<String>).value)
    .toSet();

ScrollableState _shelfScrollable(WidgetTester tester) =>
    Scrollable.of(tester.element(find.byKey(const Key('wish_shelf_plank_0'))));

Future<void> _closeListDialog(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('wish_list_dialog_close')));
  await _settle(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => AudioService.instance.resetForTest());

  group('严过关 · 固定 3 列真实坐标复算', () {
    testWidgets('iPhone 5 颗：满行 3 槽 x 步长 98、不满行首槽贴左、蛋 82pt',
        (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      final WishLocalRepository repo =
          WishLocalRepository(c.read(appDatabaseProvider));
      for (int i = 0; i < 5; i++) {
        await repo.save(_poolWish('slot_$i', dayOffset: 4 - i));
      }
      await _pumpTree(tester, container: c);
      await tester.tap(find.byKey(const Key('wish_scene_pool_button')));
      await _settle(tester, 24);

      final Rect dialog =
          tester.getRect(find.byKey(const Key('wish_pool_dialog')));
      expect(dialog.width, 342.0);
      final List<Rect> r = <Rect>[];
      for (int i = 0; i < 5; i++) {
        r.add(tester
            .getRect(find.byKey(Key('wish_shelf_egg_image_slot_$i'))));
      }
      // 独立复算：dialog.left + 16(dialog padding) + 8(panel) + 4(cell) + 4(inner) = +32
      expect(r[0].left, closeTo(dialog.left + 32, 1.0),
          reason: '首槽必须贴左（实测 ${r[0].left - dialog.left}）');
      expect(r[1].left - r[0].left, closeTo(98.0, 1.0));
      expect(r[2].left - r[1].left, closeTo(98.0, 1.0));
      expect(r[0].width, closeTo(82.0, 1.0),
          reason: 'cell 98 → 蛋 82（旧 52 淘汰）');
      // 不满行贴左：第 4/5 颗 x 与第一行第 1/2 槽完全对齐；若 center 会右移 49。
      expect(r[3].left, closeTo(r[0].left, 1.0));
      expect(r[4].left, closeTo(r[1].left, 1.0));
      expect(r[3].left - r[0].left, lessThan(10.0),
          reason: 'mainAxisAlignment 若改 center 本断言必红');
      expect(r[3].top, greaterThan(r[2].top + 20));
      final Row row0 =
          tester.widget<Row>(find.byKey(const Key('wish_shelf_row_0')));
      final Row row1 =
          tester.widget<Row>(find.byKey(const Key('wish_shelf_row_1')));
      expect(row0.children.length, 3);
      expect(row1.children.length, 2);
      expect(row1.mainAxisAlignment, MainAxisAlignment.start);
      expect(tester.takeException(), isNull);
    });

    testWidgets('iPad 12 颗：弹窗宽 600、3 槽 x 步长 184、蛋 108pt',
        (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      final WishLocalRepository repo =
          WishLocalRepository(c.read(appDatabaseProvider));
      for (int i = 0; i < 12; i++) {
        await repo.save(_poolWish('pad_$i', dayOffset: 12 - i));
      }
      await _pumpTree(tester,
          container: c, viewport: const Size(834, 1194));
      await tester.tap(find.byKey(const Key('wish_scene_pool_button')));
      await _settle(tester, 24);

      final Rect dialog =
          tester.getRect(find.byKey(const Key('wish_pool_dialog')));
      expect(dialog.width, 600.0);
      final Rect e0 =
          tester.getRect(find.byKey(const Key('wish_shelf_egg_image_pad_0')));
      final Rect e1 =
          tester.getRect(find.byKey(const Key('wish_shelf_egg_image_pad_1')));
      final Rect e2 =
          tester.getRect(find.byKey(const Key('wish_shelf_egg_image_pad_2')));
      // 独立复算：格宽 184，蛋图被 clamp 到 108 ⇒ 卡片内容宽 108+4*2=116，
      // 再加格内左右各 4 ⇒ 124，在 184 宽格内居中 ⇒ 每侧留 30。
      // 故蛋图左缘 = dialog.left + 16(dialog) + 8(panel) + 4(格padding)
      //   + 30(居中) + 4(白卡padding) = dialog.left + 62
      // （Column crossAxisAlignment.center 的中心偏移，非 Row 对齐问题）。
      expect(e0.left, closeTo(dialog.left + 62, 1.0));
      expect(e1.left - e0.left, closeTo(184.0, 1.0));
      expect(e2.left - e1.left, closeTo(184.0, 1.0));
      expect(e0.width, closeTo(108.0, 1.0));
      expect(e0.width, greaterThan(52.0 * 1.5));
      for (int row = 0; row < 4; row++) {
        expect(tester
            .widget<Row>(find.byKey(Key('wish_shelf_row_$row')))
            .children
            .length, 3);
      }
      expect(find.byKey(const Key('wish_shelf_row_4')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('严过关 · 满架调试按钮独立实测', () {
    testWidgets('开关 icon/颜色/tooltip 三态区分；树蛋集合不变',
        (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      final WishLocalRepository repo =
          WishLocalRepository(c.read(appDatabaseProvider));
      await repo.save(_mountedWish('tree_a', 0));
      await repo.save(_mountedWish('tree_b', 1));
      await _pumpTree(tester, container: c);

      final Finder btn = find.byKey(const Key('wish_tree_debug_shelf'));
      expect(btn, findsOneWidget);
      IconButton iconButton() => tester.widget<IconButton>(btn);
      IconData? iconData() => tester.widget<Icon>(find.descendant(
            of: btn,
            matching: find.byType(Icon),
          )).icon;
      final Set<String> treeBefore = _treeEggKeys(tester);
      expect(treeBefore, containsAll(<String>['wish_card_tree_a', 'wish_card_tree_b']));
      expect(iconData(), Icons.inventory_2_outlined);
      expect(iconButton().color, isNull);
      expect(iconButton().tooltip, '演示满架愿望');

      await tester.tap(btn);
      await _settle(tester);
      expect(iconData(), Icons.inventory_2);
      expect(iconButton().color, Colors.amber);
      expect(iconButton().tooltip, '关闭演示满架愿望');
      expect(_treeEggKeys(tester), treeBefore,
          reason: '满架演示绝不污染树上 _demoEggs');
      expect(_treeEggKeys(tester).any((String k) => k.contains('demo')), isFalse);

      await tester.tap(btn);
      await _settle(tester);
      expect(iconData(), Icons.inventory_2_outlined);
      expect(iconButton().color, isNull);
      expect(iconButton().tooltip, '演示满架愿望');
      expect(_treeEggKeys(tester), treeBefore);
      expect(tester.takeException(), isNull);
    });

    testWidgets('箱：30 演示蛋可滚到底 / 弹窗不撑开 / 取回空操作 / 关后恢复',
        (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      final WishLocalRepository repo =
          WishLocalRepository(c.read(appDatabaseProvider));
      await repo.save(_boxWish('real_a'));
      await repo.save(_boxWish('real_b'));
      await _pumpTree(tester, container: c);
      await tester.tap(find.byKey(const Key('wish_tree_debug_shelf')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('wish_scene_box_button')));
      await _settle(tester, 24);

      expect(find.text(_t.wishBoxListHint), findsOneWidget);
      for (int i = 0; i < kDebugDemoShelfItemCount; i++) {
        expect(find.byKey(Key('wish_shelf_egg_demo_shelf_$i')), findsOneWidget);
      }
      expect(find.byKey(kWishShelfScrollKey), findsOneWidget);
      expect(find.byKey(const Key('wish_shelf_plank_9')), findsOneWidget);
      expect(find.byKey(const Key('wish_shelf_egg_real_a')), findsNothing);
      final Rect dialog =
          tester.getRect(find.byKey(const Key('wish_box_dialog')));
      expect(dialog.height, closeTo(_kCap844, 1.0),
          reason: '满架不得撑开弹窗');
      final ScrollableState scroll = _shelfScrollable(tester);
      expect(scroll.position.maxScrollExtent, greaterThan(0.0));
      await scroll.position.moveTo(scroll.position.maxScrollExtent);
      await _settle(tester, 24);
      expect(scroll.position.pixels,
          closeTo(scroll.position.maxScrollExtent, 1.0));
      await scroll.position.moveTo(0);
      await _settle(tester, 12);

      await tester
          .tap(find.byKey(const Key('wish_shelf_restore_demo_shelf_0')));
      await _settle(tester);
      expect(find.byKey(kWishDetailDialogKey), findsNothing);
      final List<Wish> boxed =
          await c.read(wishOrchestrationServiceProvider).boxedWishes();
      expect(boxed.map((Wish w) => w.id).toList(),
          unorderedEquals(<String>['real_a', 'real_b']),
          reason: '演示取回是空操作，不写库');
      expect(find.byKey(const Key('wish_shelf_egg_demo_shelf_0')),
          findsOneWidget);

      await _closeListDialog(tester);
      await tester.tap(find.byKey(const Key('wish_tree_debug_shelf')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('wish_scene_box_button')));
      await _settle(tester);
      expect(find.byKey(const Key('wish_shelf_egg_real_a')), findsOneWidget);
      expect(find.byKey(const Key('wish_shelf_egg_demo_shelf_0')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('池：30 演示蛋全 done + 15🌟/15🤝，关后恢复真实池',
        (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      await WishLocalRepository(c.read(appDatabaseProvider))
          .save(_poolWish('real_pool'));
      await _pumpTree(tester, container: c);
      await tester.tap(find.byKey(const Key('wish_tree_debug_shelf')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('wish_scene_pool_button')));
      await _settle(tester, 24);

      expect(find.text(_t.wishPoolListHint), findsOneWidget);
      for (int i = 0; i < kDebugDemoShelfItemCount; i++) {
        expect(
          tester
              .widget<WishShelfEggImage>(
                  find.byKey(Key('wish_shelf_egg_image_demo_shelf_$i')))
              .asset,
          WishTreeArt.eggDone,
        );
      }
      int self = 0;
      int parent = 0;
      for (int i = 0; i < kDebugDemoShelfItemCount; i++) {
        if (find.byKey(Key('wish_pool_self_badge_demo_$i'))
            .evaluate()
            .isNotEmpty) {
          self++;
        }
        if (find.byKey(Key('wish_pool_parent_badge_demo_$i'))
            .evaluate()
            .isNotEmpty) {
          parent++;
        }
      }
      expect(self, 15);
      expect(parent, 15);

      await _closeListDialog(tester);
      await tester.tap(find.byKey(const Key('wish_tree_debug_shelf')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('wish_scene_pool_button')));
      await _settle(tester);
      expect(find.byKey(const Key('wish_shelf_egg_real_pool')), findsOneWidget);
      expect(find.byKey(const Key('wish_shelf_egg_demo_shelf_0')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    test('剥离注释后 if (kDebugMode) 仍紧贴调试按钮（非注释守卫）', () {
      final String raw =
          File('lib/presentation/child/pages/wish_tree_page.dart')
              .readAsStringSync();
      final String stripped = raw
          .split('\n')
          .where((String line) => !line.trimLeft().startsWith('//'))
          .join('\n');
      expect(
        RegExp(
          r"if \(kDebugMode\)\s*IconButton\(\s*key: const Key\('wish_tree_debug_shelf'\)",
        ).hasMatch(stripped),
        isTrue,
        reason: '注释里的同款字样不算数，真实代码必须被 kDebugMode 包裹',
      );
      expect(stripped.contains('_demoEggs ? _debugDemoEggList() : eggs;'),
          isTrue,
          reason: '树上 demo 唯一替换点必须零改动');
    });
  });
}
