/// 玄参 2026-11-30 第四轮 B1/B2/B3：收藏箱/愿望池弹窗「顶部说明 + 限高」与
/// 许愿树右上角「玩法说明」弹窗。
///
/// ## 守什么
///  · B1：两个列表弹窗标题行下各有一行顶部说明（收藏箱 = 玄参原话）；弹窗高度
///    **限屏高七成**（复用花园 `gardenHelpDialogMaxHeight`，不再 85% 压满），
///    内容超限时弹窗高度正好钉在 0.72 × 屏高、由内部 SingleChildScrollView 滚动；
///  · B2：AppBar 右上角 `wish_tree_help` 图标 → 玩法说明弹窗（4 条要点），
///    必须含「随专注等级提升解锁更多愿望栏」（玄参原话要求）；
///  · B3：新增 ARB 键 zh/en 同 key 集合、en 无 CJK（arb_placeholder_guard_test
///    全量跑，本文件补语义断言：rule3 必须提专注等级与愿望栏）。
///
/// ⚠️ 愿望池语义侦察（报告用）：代码里池 = **已实现愿望**（`WishPoolTile`
/// 「许愿日期 → 实现日期」+ 🌟自己做到 / 🤝家长帮做到），不是「等待确认中」
/// —— 文案按真实语义拟，派单描述有偏差已在交付报告中说明。
library wish_list_dialog_hint_height_test;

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
import 'package:sunflower_time/l10n/generated/app_localizations_en.dart';
import 'package:sunflower_time/l10n/generated/app_localizations_zh.dart';
import 'package:sunflower_time/platform/audio_service.dart';
import 'package:sunflower_time/platform/iap_service.dart';
import 'package:sunflower_time/presentation/child/pages/wish_tree_page.dart';

/// 与 garden_page.dart 的 `kGardenHelpDialogMaxHeightRatio` 同源（复用口径）。
const double _kMaxHeightRatio = 0.72;

final AppLocalizationsZh _t = AppLocalizationsZh();
final AppLocalizationsEn _en = AppLocalizationsEn();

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

/// 真 DI 装配（照 `c136_wish_tree_ui_test.dart` 同款，只覆盖基础设施 + IAP）。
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
  required Size viewport,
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

/// 打开弹窗后等它稳定（有界帧）。
Future<void> _settleDialog(WidgetTester tester) async {
  for (int i = 0; i < 16; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// 造一条已达成（在愿望池）的愿望。
Wish _poolWish(String id) => Wish(
      id: id,
      childId: kChildIdDefault,
      text: '想要一架小飞机 $id',
      status: WishStatus.fulfilled,
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
      fulfilledAt: DateTime.now().subtract(const Duration(days: 1)),
      fulfillSource: kWishFulfillSourceProgress,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => AudioService.instance.resetForTest());

  group('B3 · 新增 ARB 键语义（zh 为玄参口径、en 无 CJK）', () {
    test('收藏箱顶部说明 = 玄参原话（逐字钉死）', () {
      expect(_t.wishBoxListHint, '暂时没能实现的愿望可以先放在收藏箱里，以后再拿出来实现');
    });

    test('愿望池顶部说明与真实语义一致（池 = 已实现愿望，不是等待确认）', () {
      expect(_t.wishPoolListHint, contains('已经实现的愿望'));
    });

    test('玩法说明第 3 条必须注明「随专注等级提升解锁更多愿望栏」', () {
      expect(_t.wishHelpRule3, contains('专注等级'));
      expect(_t.wishHelpRule3, contains('愿望栏'));
    });

    test('en 六个新键无 CJK，rule3 表达 focus level / unlock slots', () {
      final RegExp cjk = RegExp(r'[\u4e00-\u9fff]');
      final List<String> enValues = <String>[
        _en.wishBoxListHint,
        _en.wishPoolListHint,
        _en.wishHelpRule1,
        _en.wishHelpRule2,
        _en.wishHelpRule3,
        _en.wishHelpRule4,
      ];
      for (final String v in enValues) {
        expect(v.trim(), isNotEmpty);
        expect(cjk.hasMatch(v), isFalse, reason: 'en 值不得残留中文：$v');
      }
      final String rule3 = _en.wishHelpRule3.toLowerCase();
      expect(rule3, contains('focus level'));
      expect(rule3, contains('slot'));
    });
  });

  group('B1 · 列表弹窗顶部说明 + 限屏高七成（真实 widget）', () {
    testWidgets('iPhone 390×844：愿望池弹窗有顶部说明、高度钉在 0.72×屏高',
        (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      final WishLocalRepository repo =
          WishLocalRepository(c.read(appDatabaseProvider));
      // 30 条池愿望 → 内容远超 607.68 上限 → 钳高分支真实被走到。
      for (int i = 0; i < 30; i++) {
        await repo.save(_poolWish('w_pool_$i'));
      }
      await _pumpTree(tester, container: c, viewport: const Size(390, 844));

      await tester.tap(find.byKey(const Key('wish_scene_pool_button')));
      await _settleDialog(tester);

      final Finder dialog = find.byKey(const Key('wish_pool_dialog'));
      expect(dialog, findsOneWidget, reason: '前置：愿望池弹窗已打开');
      expect(find.text(_t.wishPoolListHint), findsOneWidget,
          reason: '弹窗标题行下必须有一行顶部说明');

      final Rect rect = tester.getRect(dialog);
      const double cap = 844 * _kMaxHeightRatio; // 607.68
      expect(rect.height, closeTo(cap, 1.0),
          reason: '内容超限时弹窗高度必须钉在屏高七成 $cap（实测 ${rect.height}）');
      expect(rect.height, lessThan(844 * 0.85),
          reason: '不得回退到旧的 85% 屏高（压满全屏）');
      final double topGap = rect.top;
      final double bottomGap = 844 - rect.bottom;
      expect((topGap - bottomGap).abs(), lessThan(2.0),
          reason: '弹窗必须垂直居中（顶隙 $topGap ≈ 底隙 $bottomGap）');
      expect(tester.takeException(), isNull);
    });

    testWidgets('iPhone 390×844：收藏箱弹窗有玄参原话顶部说明',
        (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      await _pumpTree(tester, container: c, viewport: const Size(390, 844));

      await tester.tap(find.byKey(const Key('wish_scene_box_button')));
      await _settleDialog(tester);

      final Finder dialog = find.byKey(const Key('wish_box_dialog'));
      expect(dialog, findsOneWidget, reason: '前置：收藏箱弹窗已打开');
      expect(find.text(_t.wishBoxListHint), findsOneWidget,
          reason: '收藏箱弹窗必须显示玄参原话说明');
      // 空箱内容矮于上限 → 高度按内容收缩且 ≤ 上限（不强制钉满）。
      expect(tester.getRect(dialog).height, lessThanOrEqualTo(844 * _kMaxHeightRatio + 1.0));
      expect(tester.takeException(), isNull);
    });
  });

  group('B2 · 右上角玩法说明弹窗', () {
    testWidgets('点 wish_tree_help 图标 → 说明弹窗出现且含「专注等级解锁愿望栏」',
        (WidgetTester tester) async {
      final ProviderContainer c = await _boot();
      await _pumpTree(tester, container: c, viewport: const Size(390, 844));

      final Finder help = find.byKey(const Key('wish_tree_help'));
      expect(help, findsOneWidget, reason: 'AppBar 右上角必须有玩法说明图标');
      await tester.tap(help);
      await _settleDialog(tester);

      final Finder dialog = find.byKey(const Key('wish_help_dialog'));
      expect(dialog, findsOneWidget, reason: '点说明图标必须弹出玩法说明弹窗');
      expect(find.text(_t.wishTreeGuideTitle), findsOneWidget);
      expect(find.text(_t.wishHelpRule3), findsOneWidget,
          reason: '必须注明「随专注等级提升解锁更多愿望栏」（玄参原话要求）');
      expect(find.text(_t.wishHelpRule1), findsOneWidget);
      expect(find.text(_t.wishHelpRule4), findsOneWidget);

      final Rect rect = tester.getRect(dialog);
      expect(rect.height, lessThanOrEqualTo(844 * _kMaxHeightRatio + 1.0),
          reason: '说明弹窗同样限屏高七成（内容短则按内容收缩）');
      expect(find.byKey(const Key('wish_help_ok')), findsOneWidget);
      // 「知道啦」可关闭弹窗。
      await tester.tap(find.byKey(const Key('wish_help_ok')));
      await _settleDialog(tester);
      expect(dialog, findsNothing, reason: '点「知道啦」必须关闭说明弹窗');
      expect(tester.takeException(), isNull);
    });
  });
}
