/// 严过关 · 愿望蛋展示架独立复验（不复用工程师 test/verify/qa_wish_shelf_test.dart）。
///
/// 补工程师用例未覆盖的四条高危路径：
///  1. 取回按钮与蛋热区互不误触（点取回绝不能弹详情）；
///  2. 额度满 catch → wishBoxFullHint 引导卡真出现、数据不出箱；
///  3. 三态选图全组合真值表（箱内绝不出 eggDone）；
///  4. 固定 3 列（iPhone 342 / iPad 600 两档）+ 不满行左对齐 + 槽位稳定 +
///     蛋图放大（≥72pt）+ 独立几何复算；
///  5. 调试满架按钮的源码守卫（if (kDebugMode) 紧贴 IconButton + key）。
library qa_shelf_independent_test;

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
const double _kShelfH844 = _kCap844 - kWishShelfDialogChromeReserve;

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

Future<void> _settle(WidgetTester tester, [int frames = 20]) async {
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Wish _boxWish(String id) => Wish(
      id: id,
      childId: kChildIdDefault,
      text: '箱中愿望 $id',
      status: WishStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      releasedAt: DateTime.now().subtract(const Duration(days: 1)),
    );

/// 挂在树上的愿望：占 1 个槽（focusLevel 0 / 免费档 quota=1）。
Wish _mountedWish(String id, int slot) => Wish(
      id: id,
      childId: kChildIdDefault,
      text: '树上愿望 $id',
      status: WishStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      treeSlot: slot,
    );

Wish _poolWish(String id) => Wish(
      id: id,
      childId: kChildIdDefault,
      text: '实现愿望 $id',
      status: WishStatus.fulfilled,
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
      fulfilledAt: DateTime.now().subtract(const Duration(days: 1)),
      fulfillSource: kWishFulfillSourceChild,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => AudioService.instance.resetForTest());

  group('严过关 · 取回路径高危复验', () {
    testWidgets('点取回只走 _restore，绝不误触蛋的详情 onTap', (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      final WishLocalRepository repo =
          WishLocalRepository(c.read(appDatabaseProvider));
      await repo.save(_boxWish('qa_no_touch'));
      await _pumpTree(tester, container: c);
      await tester.tap(find.byKey(const Key('wish_scene_box_button')));
      await _settle(tester);

      expect(find.byKey(const Key('wish_collection_restore_qa_no_touch')),
          findsOneWidget);
      await tester
          .tap(find.byKey(const Key('wish_collection_restore_qa_no_touch')));
      await _settle(tester, 28);

      expect(find.byKey(kWishDetailDialogKey), findsNothing,
          reason: '取回按钮与蛋热区是兄弟节点：点取回绝不能弹详情');
      final List<Wish> boxed =
          await c.read(wishOrchestrationServiceProvider).boxedWishes();
      expect(boxed.map((Wish w) => w.id).toList(), isEmpty, reason: '取回必须真出箱');
      expect(find.text(_t.wishTreeEmptyBox), findsOneWidget,
          reason: '架子随 provider 刷新显示空态');
      expect(tester.takeException(), isNull);
    });

    testWidgets('额度满 → catch 弹 wishBoxFullHint，数据不出箱、不弹详情',
        (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      final WishLocalRepository repo =
          WishLocalRepository(c.read(appDatabaseProvider));
      // focusLevel 0 免费档 quota=1：先占满树上唯一槽。
      await repo.save(_mountedWish('qa_mounted', 0));
      await repo.save(_boxWish('qa_full'));
      await _pumpTree(tester, container: c);
      await tester.tap(find.byKey(const Key('wish_scene_box_button')));
      await _settle(tester);

      await tester
          .tap(find.byKey(const Key('wish_collection_restore_qa_full')));
      await _settle(tester, 28);

      expect(
          find.byKey(const Key('child_confirm_card_surface')), findsOneWidget,
          reason: '额度被拒必须弹统一引导卡');
      expect(find.text(_t.wishBoxFullHint), findsOneWidget,
          reason: '引导文案必须是 wishBoxFullHint 原话');
      expect(find.byKey(kWishDetailDialogKey), findsNothing,
          reason: '取回失败也不能误触详情');
      final List<Wish> boxed =
          await c.read(wishOrchestrationServiceProvider).boxedWishes();
      expect(boxed.map((Wish w) => w.id).toList(), contains('qa_full'),
          reason: 'C69：额度被拒不删数据');
      expect(tester.takeException(), isNull);
    });

    test('源码守卫：取回按钮与蛋热区兄弟节点、按钮回调接 _restore', () {
      final String shelf =
          File('lib/presentation/child/widgets/wish_shelf.dart')
              .readAsStringSync();
      final String page =
          File('lib/presentation/child/pages/wish_tree_page.dart')
              .readAsStringSync();
      expect(shelf.contains('onTap: egg.onTap,'), isTrue);
      expect(shelf.contains('onPressed: egg.onRestore,'), isTrue);
      // 热区 Container 闭合在 TextButton 之前 ⇒ 兄弟而非嵌套。
      final int tapAt = shelf.indexOf('onTap: egg.onTap,');
      final int restoreAt = shelf.indexOf('onPressed: egg.onRestore,');
      expect(restoreAt, greaterThan(tapAt));
      expect(page.contains('onRestore: () => _restore(wish, t),'), isTrue);
      expect(
          page.contains(
              'restoreKey: Key(\'wish_collection_restore_\${wish.id}\'),'),
          isTrue);
    });
  });

  group('严过关 · 详情入口保留复验', () {
    testWidgets('点箱蛋进详情：真 WishDetailBody（原文 + 换愿望/收箱），关掉回架子',
        (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      await WishLocalRepository(c.read(appDatabaseProvider))
          .save(_boxWish('qa_detail'));
      await _pumpTree(tester, container: c);
      await tester.tap(find.byKey(const Key('wish_scene_box_button')));
      await _settle(tester);

      await tester.tap(find.byKey(const Key('wish_shelf_egg_qa_detail')));
      await _settle(tester);

      expect(find.byKey(kWishDetailDialogKey), findsOneWidget);
      expect(find.byKey(const Key('wish_detail_text')), findsOneWidget,
          reason: '必须是完整详情卡 WishDetailBody，不是占位壳');
      expect(
        find.descendant(
          of: find.byKey(kWishDetailDialogKey),
          matching: find.text('箱中愿望 qa_detail'),
        ),
        findsOneWidget,
        reason: '详情卡正文是愿望原文',
      );
      expect(find.byKey(const Key('wish_detail_change')), findsOneWidget,
          reason: '「换愿望」入口保留');
      expect(find.byKey(const Key('wish_detail_collect')), findsOneWidget,
          reason: '「收箱」入口保留');
      // 其余入口（办法/达成/进池）由 WishDetailBody 按愿望状态派生，
      // 其源码在本批零改动，由 C152~C155 回归用例覆盖。
      final NavigatorState nav =
          Navigator.of(tester.element(find.byKey(kWishDetailDialogKey)));
      nav.pop();
      await _settle(tester);
      expect(find.byKey(kWishDetailDialogKey), findsNothing);
      expect(find.byKey(kWishShelfKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('源码守卫：_openDetail / WishDetailBody 本批零改动', () async {
      final ProcessResult result = await Process.run('git', <String>[
        'diff',
        '-U0',
        '--',
        'lib/presentation/child/widgets/wish_card_detail.dart',
      ]);
      expect(result.exitCode, 0);
      expect((result.stdout as String).trim(), isEmpty,
          reason: '详情卡文件必须零 diff');
      final String page =
          File('lib/presentation/child/pages/wish_tree_page.dart')
              .readAsStringSync();
      expect(page.contains('void _openDetail(Wish wish, AppLocalizations t)'),
          isTrue);
      expect(page.contains('WishDetailBody('), isTrue);
    });
  });

  group('严过关 · 三态真值表全组合', () {
    test('achieved=true 恒 done；false 恒 wish/growing，绝不出 done', () {
      for (final bool achieved in <bool>[true, false]) {
        for (final int wayCount in <int>[0, 1, 2, 9]) {
          for (final String? tagKey in <String?>[null, 'overBudget']) {
            final Wish wish = Wish(
              id: 'truth',
              childId: kChildIdDefault,
              text: '真值',
              status: WishStatus.pending,
              createdAt: DateTime.now(),
              tagKey: tagKey,
            );
            final String asset = wishShelfEggAssetOf(
              wish: wish,
              wayCount: wayCount,
              achieved: achieved,
            );
            if (achieved) {
              expect(asset, WishTreeArt.eggDone,
                  reason: 'achieved=true / way=$wayCount / tag=$tagKey');
            } else {
              expect(asset, isNot(WishTreeArt.eggDone),
                  reason: '箱内绝不出 eggDone（way=$wayCount / tag=$tagKey）');
              expect(
                asset,
                wayCount >= 1 ? WishTreeArt.eggGrowing : WishTreeArt.eggWish,
                reason: '箱内 way=$wayCount / tag=$tagKey',
              );
            }
          }
        }
      }
    });
  });

  group('严过关 · 固定 3 列与几何复算', () {
    testWidgets('iPhone 390 → 弹窗宽 342、架子高 547.68、3 列 10 条搁板',
        (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      final WishLocalRepository repo =
          WishLocalRepository(c.read(appDatabaseProvider));
      for (int i = 0; i < 30; i++) {
        await repo.save(_poolWish('geo_qa_$i'));
      }
      await _pumpTree(tester, container: c);
      await tester.tap(find.byKey(const Key('wish_scene_pool_button')));
      await _settle(tester, 24);

      final Rect dialog =
          tester.getRect(find.byKey(const Key('wish_pool_dialog')));
      expect(dialog.width, 342.0, reason: '390−48=342');
      expect(dialog.height, closeTo(_kCap844, 1.0),
          reason: '0.72×844=607.68，实测 ${dialog.height}');
      final Rect shelf = tester.getRect(find.byKey(kWishShelfKey));
      expect(shelf.height, closeTo(_kShelfH844, 1.0),
          reason: '架子高=607.68−60=547.68，实测 ${shelf.height}');
      expect(find.byKey(kWishShelfScrollKey), findsOneWidget);

      // 342 弹窗 − 左右 padding 32 − 底板 padding 16 = 294 ⇒ 格宽 294/3=98。
      expect(kWishShelfColumns, 3, reason: '列数真源必须钉死为 3');
      expect(find.byKey(const Key('wish_shelf_row_0')), findsOneWidget);
      expect(find.byKey(const Key('wish_shelf_row_9')), findsOneWidget,
          reason: '30 条 / 固定 3 列 = 10 行');
      expect(find.byKey(const Key('wish_shelf_plank_9')), findsOneWidget);
      for (int row = 0; row < 10; row++) {
        final Row r =
            tester.widget<Row>(find.byKey(Key('wish_shelf_row_$row')));
        expect(r.children.length, 3, reason: '固定 3 列，第 $row 行 3 颗');
        expect(r.mainAxisAlignment, MainAxisAlignment.start);
      }
      for (int i = 0; i < 30; i++) {
        final Rect r =
            tester.getRect(find.byKey(Key('wish_shelf_egg_image_geo_qa_$i')));
        expect(r.left, greaterThanOrEqualTo(dialog.left - 1));
        expect(r.right, lessThanOrEqualTo(dialog.right + 1));
        expect(r.width, greaterThanOrEqualTo(72.0),
            reason: '旧 52pt 小蛋必须淘汰（实测 ${r.width}）');
        expect(r.width, lessThanOrEqualTo(108.5));
      }
      // 同排 3 颗从左到右，坐标与索引一一对应。
      final Rect e0 = tester
          .getRect(find.byKey(const Key('wish_shelf_egg_image_geo_qa_0')));
      final Rect e1 = tester
          .getRect(find.byKey(const Key('wish_shelf_egg_image_geo_qa_1')));
      final Rect e2 = tester
          .getRect(find.byKey(const Key('wish_shelf_egg_image_geo_qa_2')));
      expect(e0.top, closeTo(e1.top, 1.0));
      expect(e1.top, closeTo(e2.top, 1.0));
      expect(e0.right, lessThan(e1.left));
      expect(e1.right, lessThan(e2.left));
      expect(tester.takeException(), isNull);
    });

    testWidgets('iPad 834 → 弹窗宽封顶 600、仍 3 列、大蛋不越界',
        (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      final WishLocalRepository repo =
          WishLocalRepository(c.read(appDatabaseProvider));
      for (int i = 0; i < 12; i++) {
        await repo.save(_poolWish('pad_$i'));
      }
      await _pumpTree(tester, container: c, viewport: const Size(834, 1194));
      await tester.tap(find.byKey(const Key('wish_scene_pool_button')));
      await _settle(tester, 24);

      final Rect dialog =
          tester.getRect(find.byKey(const Key('wish_pool_dialog')));
      expect(dialog.width, 600.0, reason: 'min(834−48, 600)=600');
      // 600 − 32 − 16 = 552 ⇒ 格宽 552/3=184（不再是 6 列）；12 条 = 4 行。
      expect(find.byKey(const Key('wish_shelf_row_0')), findsOneWidget);
      expect(find.byKey(const Key('wish_shelf_row_1')), findsOneWidget);
      expect(find.byKey(const Key('wish_shelf_row_3')), findsOneWidget,
          reason: '12 条 / 固定 3 列 = 4 行（旧 6 列 2 行已淘汰）');
      expect(find.byKey(const Key('wish_shelf_plank_3')), findsOneWidget);
      for (int row = 0; row < 4; row++) {
        final Row r =
            tester.widget<Row>(find.byKey(Key('wish_shelf_row_$row')));
        expect(r.children.length, 3, reason: 'iPad 也必须固定 3 列');
        expect(r.mainAxisAlignment, MainAxisAlignment.start);
      }
      for (int i = 0; i < 12; i++) {
        final Rect r =
            tester.getRect(find.byKey(Key('wish_shelf_egg_image_pad_$i')));
        expect(r.left, greaterThanOrEqualTo(dialog.left - 1));
        expect(r.right, lessThanOrEqualTo(dialog.right + 1));
        expect(r.width, greaterThan(100.0),
            reason: 'iPad 蛋图必须接近 100pt（实测 ${r.width}）');
        expect(r.width, lessThanOrEqualTo(108.5));
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('严过关 · 调试满架按钮源码守卫', () {
    test('if (kDebugMode) 紧贴 IconButton + key；树上 demo 写点零改动', () {
      final String src =
          File('lib/presentation/child/pages/wish_tree_page.dart')
              .readAsStringSync();
      final RegExp guard = RegExp(
        r"if \(kDebugMode\)\s*IconButton\(\s*key: const Key\('wish_tree_debug_shelf'\)",
      );
      expect(guard.hasMatch(src), isTrue,
          reason: 'release 构建必须整按钮裁剪；正则只认真实代码不认注释');
      expect(src.contains('bool _demoShelfItems = false;'), isTrue);
      expect(src.contains('_demoEggs ? _debugDemoEggList() : eggs'), isTrue,
          reason: '树上 _demoEggs 唯一替换点不得改写');
      expect(src.contains('kDebugDemoShelfItemCount = 30'), isTrue);
    });
  });

  group('严过关 · 弹窗骨架 / hint / 关闭', () {
    testWidgets('hint 原话逐字 + 关闭按钮可关（箱与池）', (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      await _pumpTree(tester, container: c);
      await tester.tap(find.byKey(const Key('wish_scene_box_button')));
      await _settle(tester);
      expect(find.text(_t.wishBoxListHint), findsOneWidget);
      expect(find.byKey(const Key('wish_list_dialog_close')), findsOneWidget);
      await tester.tap(find.byKey(const Key('wish_list_dialog_close')));
      await _settle(tester);
      expect(find.byKey(const Key('wish_box_dialog')), findsNothing);

      await tester.tap(find.byKey(const Key('wish_scene_pool_button')));
      await _settle(tester);
      expect(find.text(_t.wishPoolListHint), findsOneWidget);
      expect(find.byKey(const Key('wish_list_dialog_close')), findsOneWidget);
      await tester.tap(find.byKey(const Key('wish_list_dialog_close')));
      await _settle(tester);
      expect(find.byKey(const Key('wish_pool_dialog')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
