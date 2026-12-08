/// 许愿树挂载位额度 · DI 接线回归（bugfix：Lv7 只能挂 1 个蛋）。
///
/// 钉死三件事：
///  1. `wishFocusLevelProvider` 不再恒 0 —— `currentFocusLevelProvider` settle 后
///     必须把真实等级投进同步缓存；
///  2. Lv7 免费档额度 = 3、Lv0 = 1、升级后额度随之提升；
///  3. 显示额度（wishBadgeProvider.quota）与提交额度（createWish 闸门）同源，
///     且切孩子后跟随当前孩子刷新；超额只拦新增、绝不删存量（C69）。
library wish_focus_level_wiring_test;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sunflower_time/core/constants/prd_params.dart';
import 'package:sunflower_time/core/di/providers.dart';
import 'package:sunflower_time/data/local/database/app_database.dart' as db;
import 'package:sunflower_time/data/local/repositories/wish_local_repository.dart';
import 'package:sunflower_time/domain/entities/enums.dart';
import 'package:sunflower_time/domain/entities/focus_session.dart';
import 'package:sunflower_time/domain/entities/focus_stats.dart';
import 'package:sunflower_time/domain/entities/wish.dart';
import 'package:sunflower_time/domain/repositories/focus_repository.dart';
import 'package:sunflower_time/domain/services/wish_orchestration_service.dart';
import 'package:sunflower_time/presentation/child/state/wish_state.dart';

/// 可变专注统计桩：改 [totalFocusMinutes] 后自增修订号即可模拟升级 / 切孩子。
class _MutableFocusRepo implements FocusRepository {
  _MutableFocusRepo(this.totalFocusMinutes);

  double totalFocusMinutes;

  @override
  Future<FocusStats> totalStats() async => FocusStats(
        totalFocusMinutes: totalFocusMinutes,
        totalSessions: 1,
        totalValidDays: 1,
      );

  @override
  Future<void> saveSession(FocusSession session) async {}

  @override
  Future<List<FocusSession>> sessionsOfDay(String dayKey) async =>
      <FocusSession>[];

  @override
  Future<int> countValidFocusDaysLastWeek(DateTime now) async => 0;
}

Future<SharedPreferences> _freshPrefs() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  return SharedPreferences.getInstance();
}

ProviderContainer _container({
  required db.AppDatabase database,
  required SharedPreferences prefs,
  required FocusRepository focus,
}) =>
    ProviderContainer(overrides: <Override>[
      appDatabaseProvider.overrideWithValue(database),
      sharedPreferencesProvider.overrideWithValue(prefs),
      focusRepositoryProvider.overrideWithValue(focus),
    ]);

Future<void> _seedWish(
  WishLocalRepository wishes, {
  required String id,
  required int slot,
}) async {
  await wishes.save(Wish(
    id: id,
    childId: kChildIdDefault,
    text: 'wiring wish $id',
    status: WishStatus.pending,
    createdAt: DateTime(2026, 12, 1),
    treeSlot: slot,
  ));
}

Future<int> _quota(ProviderContainer c) =>
    c.read(wishOrchestrationServiceProvider).currentWishSlotQuota();

/// Lv7 门槛 = 900 分钟（kFocusLevelThresholdMinutes[6]）。
const double kLv7Minutes = 900.0;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DI 接线：专注等级同步缓存不再是恒 0', () {
    test('Lv7 免费档 → 等级 7 / 同步缓存 7 / 额度 3（三处判定点同源）', () async {
      final db.AppDatabase database =
          db.AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final ProviderContainer c = _container(
        database: database,
        prefs: await _freshPrefs(),
        focus: _MutableFocusRepo(kLv7Minutes),
      );
      addTearDown(c.dispose);

      // Act：等权威 provider settle（徽标页真实路径就是先 await 它）。
      final int level = await c.read(currentFocusLevelProvider.future);

      // Assert：等级、同步缓存、领域额度、徽标额度全部一致。
      expect(level, 7, reason: '900 分钟 = Lv7');
      expect(c.read(wishFocusLevelProvider), 7,
          reason: 'DI 同步缓存必须被真实等级写入，禁止再恒 0');
      expect(await _quota(c), 3,
          reason: 'Lv7 跨过称号节点 1、5 ⇒ base 1 + 2 = 3');
      final WishBadge badge = await c.read(wishBadgeProvider.future);
      expect(badge.focusLevel, 7);
      expect(badge.quota, 3);
    });

    test('Lv0（累计不足 60 分钟）→ 同步缓存 0 / 额度 1', () async {
      final db.AppDatabase database =
          db.AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final ProviderContainer c = _container(
        database: database,
        prefs: await _freshPrefs(),
        focus: _MutableFocusRepo(0.0),
      );
      addTearDown(c.dispose);

      expect(await c.read(currentFocusLevelProvider.future), 0);
      expect(c.read(wishFocusLevelProvider), 0);
      expect(await _quota(c), 1);
      final WishBadge badge = await c.read(wishBadgeProvider.future);
      expect(badge.focusLevel, 0);
      expect(badge.quota, 1);
    });

    test('等级提升后额度随之提升（0 → 7：1 → 3），缓存跟随重算', () async {
      final db.AppDatabase database =
          db.AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final _MutableFocusRepo focus = _MutableFocusRepo(0.0);
      final ProviderContainer c = _container(
        database: database,
        prefs: await _freshPrefs(),
        focus: focus,
      );
      addTearDown(c.dispose);

      expect(await c.read(currentFocusLevelProvider.future), 0);
      expect(await _quota(c), 1);

      // Act：模拟完成专注结算 → 修订号变化 → 等级 / 额度重算。
      focus.totalFocusMinutes = kLv7Minutes;
      c.read(economyRevisionProvider.notifier).state++;

      // Assert：缓存与额度同步升级。
      expect(await c.read(currentFocusLevelProvider.future), 7);
      expect(c.read(wishFocusLevelProvider), 7);
      expect(await _quota(c), 3);
      final WishBadge badge = await c.read(wishBadgeProvider.future);
      expect(badge.focusLevel, 7);
      expect(badge.quota, 3);
    });

    test('切孩子后等级 / 额度跟随当前孩子刷新（childProfileRevisionProvider）',
        () async {
      final db.AppDatabase database =
          db.AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final _MutableFocusRepo focus = _MutableFocusRepo(kLv7Minutes);
      final ProviderContainer c = _container(
        database: database,
        prefs: await _freshPrefs(),
        focus: focus,
      );
      addTearDown(c.dispose);

      expect(await c.read(currentFocusLevelProvider.future), 7);
      expect(await _quota(c), 3);

      // Act：切到另一个孩子（其专注统计不同）→ 档案修订号变化。
      focus.totalFocusMinutes = 0.0;
      c.read(childProfileRevisionProvider.notifier).state++;

      // Assert：等级与额度都跟随新孩子。
      expect(await c.read(currentFocusLevelProvider.future), 0);
      expect(c.read(wishFocusLevelProvider), 0);
      expect(await _quota(c), 1);
      final WishBadge badge = await c.read(wishBadgeProvider.future);
      expect(badge.focusLevel, 0);
      expect(badge.quota, 1);
    });
  });

  group('显示额度 == 提交额度 + C69 只拦新增', () {
    test('Lv7 下第 3 个可挂、第 4 个被拒；降级后台上 3 个完好无损', () async {
      final db.AppDatabase database =
          db.AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final _MutableFocusRepo focus = _MutableFocusRepo(kLv7Minutes);
      final ProviderContainer c = _container(
        database: database,
        prefs: await _freshPrefs(),
        focus: focus,
      );
      addTearDown(c.dispose);

      await c.read(currentFocusLevelProvider.future); // settle 同步缓存
      final WishLocalRepository wishes = WishLocalRepository(database);
      await _seedWish(wishes, id: 'w1', slot: 0);
      await _seedWish(wishes, id: 'w2', slot: 1);
      final WishBadge before = await c.read(wishBadgeProvider.future);
      expect(before.mounted, 2);
      expect(before.quota, 3, reason: '显示额度 Lv7 = 3');

      final WishOrchestrationService service =
          c.read(wishOrchestrationServiceProvider);
      // 第 3 个：显示与提交都放行。
      await service.createWish(
        text: 'third wish',
        category: WishCategory.other,
        now: DateTime(2026, 12, 2),
        maxTextLength: kWishTextMaxLengthZh,
      );
      expect((await wishes.mounted()).length, 3);

      // 第 4 个：提交闸门必须按同一额度拒绝。
      expect(
        service.createWish(
          text: 'fourth wish',
          category: WishCategory.other,
          now: DateTime(2026, 12, 2),
          maxTextLength: kWishTextMaxLengthZh,
        ),
        throwsA(isA<StateError>()),
      );
      expect((await wishes.mounted()).length, 3, reason: '超额不落库');

      // Act：等级降到 Lv0（额度 1），但有 3 条存量。
      focus.totalFocusMinutes = 0.0;
      c.read(economyRevisionProvider.notifier).state++;
      await c.read(currentFocusLevelProvider.future);
      final WishBadge after = await c.read(wishBadgeProvider.future);
      expect(after.focusLevel, 0);
      expect(after.quota, 1, reason: '显示额度随等级降到 1');
      expect(after.mounted, 3, reason: 'C69：降级绝不删已存愿望');
      expect(await _quota(c), after.quota,
          reason: '提交额度 == 显示额度');
      final List<Wish> mounted = await wishes.mounted();
      expect(mounted.length, 3);
      expect(mounted.map((Wish w) => w.id), containsAll(<String>['w1', 'w2']),
          reason: '存量愿望逐条保留');
    });
  });
}
