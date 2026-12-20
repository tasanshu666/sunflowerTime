/// 全局装配（§2.1）。领域服务只依赖 Repository 接口；此处注入本地实现，
/// G2+ 切换云同步时仅需在此替换实现，领域层零改动。
library providers;

import 'dart:async' show unawaited;

import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:sunflower_time/core/constants/prd_params.dart';
import 'package:sunflower_time/core/constants/entitlement_matrix.dart';
import 'package:sunflower_time/core/i18n/app_language.dart';
import 'package:sunflower_time/core/i18n/app_locale_controller.dart';
import 'package:sunflower_time/core/i18n/seed_l10n.dart';
import 'package:sunflower_time/l10n/generated/app_localizations.dart'
    show lookupAppLocalizations;
// `Task` / `CheckIn` in this file always mean domain entities (A-T03 hooks);
// drift rows with the same names are hidden to avoid ambiguous imports.
import 'package:sunflower_time/data/local/database/app_database.dart'
    hide Task, CheckIn;
import 'package:sunflower_time/data/local/focus_level_prefs_store.dart';
import 'package:sunflower_time/data/local/guard_energy_prefs_store.dart';
import 'package:sunflower_time/data/local/guard_state_prefs_store.dart';
import 'package:sunflower_time/data/local/guard_ultimate_energy_prefs_store.dart';
import 'package:sunflower_time/data/local/repositories/focus_local_repository.dart';
import 'package:sunflower_time/data/local/repositories/weekly_pool_local_repository.dart';
import 'package:sunflower_time/data/local/repositories/reward_local_repository.dart';
import 'package:sunflower_time/data/local/repositories/settings_local_repository.dart';
import 'package:sunflower_time/data/local/repositories/sunlight_local_repository.dart';
import 'package:sunflower_time/data/local/repositories/tracking_local_repository.dart';
import 'package:sunflower_time/data/local/repositories/plant_local_repository.dart';
import 'package:sunflower_time/data/local/repositories/pot_disturbance_local_repository.dart';
import 'package:sunflower_time/data/local/repositories/task_local_repository.dart';
import 'package:sunflower_time/data/local/repositories/wish_local_repository.dart';
import 'package:sunflower_time/data/local/repositories/eye_care_log_local_repository.dart';
import 'package:sunflower_time/data/local/repositories/child_profile_local_repository.dart';
import 'package:sunflower_time/data/local/repositories/entitlement_local_repository.dart';
import 'package:sunflower_time/data/local/secure_entitlement_store.dart';
import 'package:sunflower_time/data/local/secure_store.dart';
import 'package:sunflower_time/data/local/pending_order_store.dart';
import 'package:sunflower_time/data/remote/alipay_api_client.dart';
import 'package:sunflower_time/data/local/settings_store.dart';
import 'package:sunflower_time/domain/entities/child_profile.dart';
import 'package:sunflower_time/domain/entities/check_in.dart';
import 'package:sunflower_time/domain/entities/entitlement.dart';
import 'package:sunflower_time/domain/entities/enums.dart';
import 'package:sunflower_time/domain/entities/guard_ultimate_energy.dart';
import 'package:sunflower_time/domain/entities/task.dart';
import 'package:sunflower_time/domain/entities/wish.dart';
import 'package:sunflower_time/domain/repositories/entitlement_repository.dart';
import 'package:sunflower_time/domain/repositories/focus_repository.dart';
import 'package:sunflower_time/domain/repositories/bloom_reward_repository.dart';
import 'package:sunflower_time/domain/repositories/plant_repository.dart';
import 'package:sunflower_time/domain/repositories/pot_disturbance_repository.dart';
import 'package:sunflower_time/domain/repositories/weekly_pool_repository.dart';
import 'package:sunflower_time/domain/repositories/reward_repository.dart';
import 'package:sunflower_time/domain/repositories/settings_repository.dart';
import 'package:sunflower_time/domain/repositories/sunlight_repository.dart';
import 'package:sunflower_time/domain/repositories/task_repository.dart';
import 'package:sunflower_time/domain/repositories/eye_care_log_repository.dart';
import 'package:sunflower_time/domain/repositories/child_profile_repository.dart';
import 'package:sunflower_time/domain/repositories/focus_level_store.dart';
import 'package:sunflower_time/domain/repositories/guard_energy_store.dart';
import 'package:sunflower_time/domain/repositories/guard_state_store.dart';
import 'package:sunflower_time/domain/repositories/guard_ultimate_energy_store.dart';
import 'package:sunflower_time/domain/repositories/tracking_repository.dart';
import 'package:sunflower_time/domain/repositories/wish_repository.dart';
import 'package:sunflower_time/domain/repositories/wish_task_repository.dart';
import 'package:sunflower_time/domain/services/focus_level_service.dart';
import 'package:sunflower_time/domain/services/guard_service.dart';
import 'package:sunflower_time/domain/services/guard_ultimate_service.dart';
import 'package:sunflower_time/domain/services/guard_voucher.dart';
import 'package:sunflower_time/domain/services/plant_perk.dart';
import 'package:sunflower_time/domain/services/sunlight_service.dart';
import 'package:sunflower_time/domain/services/task_checkin_service.dart';
import 'package:sunflower_time/domain/services/anti_addiction_service.dart';
import 'package:sunflower_time/domain/services/account_service.dart';
import 'package:sunflower_time/domain/services/wish_orchestration_service.dart';
import 'package:sunflower_time/domain/services/entitlement_service.dart';
import 'package:sunflower_time/domain/services/alipay_unlock_controller.dart';
import 'package:sunflower_time/domain/services/revocation_sync_service.dart';
import 'package:sunflower_time/domain/services/weekly_pool_service.dart';
import 'package:sunflower_time/domain/services/redemption_orchestration_service.dart';
import 'package:sunflower_time/domain/services/plant_growth_service.dart';
import 'package:sunflower_time/domain/services/empty_pot_service.dart';
import 'package:sunflower_time/domain/services/focus_report_service.dart';
import 'package:sunflower_time/domain/services/data_management_service.dart';
import 'package:sunflower_time/domain/services/memoir_service.dart';
import 'package:sunflower_time/platform/audio_service.dart';
import 'package:sunflower_time/platform/iap_service.dart';
import 'package:sunflower_time/platform/alipay_bridge.dart';
import 'package:sunflower_time/domain/entities/settings.dart';
import 'package:sunflower_time/presentation/child/state/app_usage_controller.dart';
// 许愿树等级权威源（A-T03 冻结层）：本文件只读它、绝不修改该文件。
import 'package:sunflower_time/presentation/child/state/wish_state.dart'
    show currentFocusLevelProvider;

/// SharedPreferences 实例（main 初始化后 override 注入，见 main.dart）。
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) =>
      throw UnimplementedError('sharedPreferencesProvider 必须在 main 中 override'),
);

/// 系统安全区（家长 PIN 哈希 + salt）。
final secureStoreProvider = Provider<SecureStore>((ref) => SecureStore());

/// 加密本地库（Drift + SQLCipher，Lazy 打开）。
final appDatabaseProvider = Provider<AppDatabase>((ref) => AppDatabase());

/// 首启同意标记存储（shared_preferences 封装）。
final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => SettingsStore(ref.watch(sharedPreferencesProvider)),
);

/// 界面语言（i18n B1 批次，架构设计定稿）。
///
/// 初始值 `system`（构造安全，不触 SP）；冷启动由 `main` 读 SP 存档后
/// `overrideWithValue` 落真值并同步 `AppLocaleController.init`。切换语言的
/// 写入口统一走 `LanguagePicker.applyLanguage`（`AppLocaleController.set` +
/// 更新本 Provider）。App 壳 watch 本值 → `locale:` 即时生效。
final appLanguageProvider = StateProvider<AppLanguage>(
  (ref) => AppLanguage.system,
);

// ── Repository 装配 ───────────────────────────────────────────────
// C90 期 2：六张隔离表（plants / focus_sessions / sunlight_ledgers / tasks /
// check_ins / eye_care_logs）的仓储实现统一注入 accountService —— 写入落当前
// 孩子、读取按当前孩子过滤；🔴 仓储接口签名一律不变。⚠️ 装配顺序无环：
// accountService → childProfileRepository / settingsRepository / prefs，
// 不回指下列任何仓储。
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsLocalRepository(ref.watch(appDatabaseProvider)),
);
final sunlightRepositoryProvider = Provider<SunlightRepository>(
  (ref) => SunlightLocalRepository(ref.watch(appDatabaseProvider),
      account: ref.watch(accountServiceProvider)),
);
final focusRepositoryProvider = Provider<FocusRepository>(
  (ref) => FocusLocalRepository(ref.watch(appDatabaseProvider),
      account: ref.watch(accountServiceProvider)),
);
final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => TaskLocalRepository(ref.watch(appDatabaseProvider),
      account: ref.watch(accountServiceProvider)),
);

/// 护眼记录仓储（玄参 2026-10-09：家长报告护眼统计）。
final eyeCareLogRepositoryProvider = Provider<EyeCareLogRepository>(
  (ref) => EyeCareLogLocalRepository(ref.watch(appDatabaseProvider),
      account: ref.watch(accountServiceProvider)),
);

/// 本地植物仓储单例（同时实现 [PlantRepository] 与 [BloomRewardRepository]，
/// 共用同一 [AppDatabase]）；两个接口各暴露一个 Provider 供不同消费方注入。
final plantLocalRepositoryProvider = Provider<PlantLocalRepository>(
  (ref) => PlantLocalRepository(ref.watch(appDatabaseProvider),
      account: ref.watch(accountServiceProvider)),
);
final plantRepositoryProvider = Provider<PlantRepository>(
  (ref) => ref.watch(plantLocalRepositoryProvider),
);
final bloomRewardRepositoryProvider = Provider<BloomRewardRepository>(
  (ref) => ref.watch(plantLocalRepositoryProvider),
);

/// 空花盆干扰物仓储（F155-B，玄参 2026-10-27 拍板）：空盆每天独立 roll 杂草 / 害虫。
///
/// 与植物仓储同款装配口径（C90 期 2）：写入落当前孩子、读取按当前孩子过滤。
/// 纯 widget 测试宿主未注入 DB 时，消费方（花园页）自行 try/catch 降级 —— 见
/// `garden_page._reload` 的空盆段注释。
final potDisturbanceRepositoryProvider = Provider<PotDisturbanceRepository>(
  (ref) => PotDisturbanceLocalRepository(
    ref.watch(appDatabaseProvider),
    account: ref.watch(accountServiceProvider),
  ),
);

/// 空花盆干扰物服务（F155-B）：每日 roll / 拔草 / 除虫 / 种下即清。
///
/// 与经济账本同源（[SunlightRepository.append]）；`refType` 复用植物侧的
/// `kGardenWeedRefType` / `kGardenPestRefType`（`refId = 'pot:<potIndex>'`）。
final emptyPotServiceProvider = Provider<EmptyPotService>(
  (ref) => EmptyPotService(
    disturbances: ref.watch(potDisturbanceRepositoryProvider),
    ledger: ref.watch(sunlightRepositoryProvider),
    onEconomyChanged: () => ref.read(economyRevisionProvider.notifier).state++,
  ),
);
final rewardRepositoryProvider = Provider<RewardRepository>(
  (ref) => RewardLocalRepository(ref.watch(appDatabaseProvider),
      account: ref.watch(accountServiceProvider)),
);
final trackingRepositoryProvider = Provider<TrackingRepository>(
  (ref) => TrackingLocalRepository(ref.watch(appDatabaseProvider)),
);
final weeklyPoolRepositoryProvider = Provider<WeeklyPoolRepository>(
  (ref) => WeeklyPoolLocalRepository(ref.watch(appDatabaseProvider),
      account: ref.watch(accountServiceProvider)),
);

/// 阳光记账与软顶服务（T10，§4.5 / §3.2）。专注页结算时读取。
///
/// 注：专注引擎 [FocusEngine] 与在场检测 [PresenceDetector] 为**单场生命周期对象**，
/// 由专注页在 `initState` 中按本次 planned 时长创建、`dispose` 时释放，故不在此装配。
///
/// 🔴 B13.20：注入守卫券服务 + childId —— 专注加成券（加餐 +10 / 放大 +20%）
/// 在专注结算时自动生效，走独立 `guard_focus_bonus` refType，不占每日专注额度。
///
/// 🔴 券注入是**可选增强**，不是主链路依赖：guard 存储不可用的环境（部分测试
/// 宿主未 override `guardStateStoreProvider` / prefs 缺失）下必须**降级为
/// null**（= 无券、专注结算逐位旧行为），绝不能让「读券失败」把专注结算
/// 主链路一起拖死。降级模式与 `garden_page` 的批量接线（try/catch 读
/// `guardVoucherProvider`）同源。
final sunlightServiceProvider = Provider<SunlightService>(
  (ref) {
    GuardVoucherService? guardVouchers;
    try {
      guardVouchers = ref.watch(guardVoucherProvider);
    } catch (_) {
      // 券服务建不出来（无 prefs / 无存储）⇒ 无券注入，专注结算不受影响。
      guardVouchers = null;
    }
    // 守卫大招能量 writer：可选增强，与券服务同款降级（无 prefs 时 null）。
    UltimateFocusWriter? ultimateFocusWriter;
    try {
      ultimateFocusWriter = ref.watch(guardUltimateServiceProvider);
    } catch (_) {
      ultimateFocusWriter = null;
    }
    return SunlightService(
      ledger: ref.watch(sunlightRepositoryProvider),
      focus: ref.watch(focusRepositoryProvider),
      guardVouchers: guardVouchers,
      childId: () => ref.read(accountServiceProvider).childId,
      ultimateFocusWriter: ultimateFocusWriter,
    );
  },
);

/// 家长 PIN 是否已设置（供路由守卫 / 家长端入口读取）。
final pinSetupProvider = FutureProvider<bool>(
  (ref) => ref.watch(secureStoreProvider).hasPin(),
);

/// 全局设置（FutureProvider 包装 [SettingsRepository]，供 UI 异步读取）。
///
/// 防沉迷页/入口页读取休息时长等字段时复用，避免各自直接拿 Repository。
final settingsProvider = FutureProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).getSettings(),
);

/// 防沉迷服务（T11，§6.1 / §6.3）。
///
/// 领域服务零依赖，此处装配为单例 Provider，便于替换与单测。
final antiAddictionServiceProvider = Provider<AntiAddictionService>(
  (ref) => AntiAddictionService(),
);

/// 本次「已休息满足」标记（T11，§6.3）。
///
/// 休息页倒计时归零后置 true；入口页 evaluate 命中 restRequired 后放行，
/// 并在启动专注时清零（用完即焚）。
final restSatisfiedProvider = StateProvider<bool>((ref) => false);

/// 单例音频服务（M2 音频模块，§1.1）。跨 focus/settle 页面复用，避免重复 new 播放器。
final audioServiceProvider =
    Provider<AudioService>((ref) => AudioService.instance);

// ── M2 经济与商店核销：服务装配（T-C 独占本段）────────────────────────────

/// 孩子档案仓储（C90 期 1，Drift `child_profiles` 表实现）。
final childProfileRepositoryProvider = Provider<ChildProfileRepository>(
  (ref) => ChildProfileLocalRepository(ref.watch(appDatabaseProvider)),
);

/// 账号服务（C90 期 1 真实现：本地多档案 + 家长天地切换；云同步仍留桩，C1）。
///
/// 全量依赖注入后具备多档案能力；冷启动由 main 调 `initialize()`
///（空表补建默认孩子 + 从 SP 恢复活跃孩子）。
///
/// C90 期 2 第二批：更多消费方（reward / weeklyPool 仓储、childAgeTierProvider、
/// PlantGrowthService）watch 本 Provider —— 装配改为**容错**：任一依赖不可用
///（如测试环境未 override `sharedPreferencesProvider` / `appDatabaseProvider`）时
/// 回退**无参旧桩**（childId 恒 kChildIdDefault、currentProfile 恒 null，不触库），
/// 与「无参 = 旧行为」口径一致；生产 main 全量 override，永远走全量依赖分支。
final accountServiceProvider = Provider<AccountService>((ref) {
  try {
    return AccountService(
      children: ref.watch(childProfileRepositoryProvider),
      settings: ref.watch(settingsRepositoryProvider),
      prefs: ref.watch(sharedPreferencesProvider),
      // i18n B3（T05）：默认孩子名不再是领域层的中文字面量，改由这里按**当前
      // 生效 locale** 注入 ARB 的 `shared_default_child_name`（zh = 孩子 / en = Child）。
      // 用闭包延迟求值：provider 建好之后切语言，下次补建档案时取到的就是新语言。
      defaultChildName: () => defaultChildName(
        lookupAppLocalizations(AppLocaleController.current),
      ),
    );
  } catch (_) {
    return AccountService();
  }
});

/// 档案修订号（C90 期 1，仿 [economyRevisionProvider] 模式）。
///
/// 家长天地新建 / 切换孩子成功后自增；档案相关 UI（`ChildProfileBar` 等）
/// watch 本值即自动刷新，无需回调。期 2 数据隔离落地后，孩子端经济展示
/// 也应挂本修订号。
final childProfileRevisionProvider = StateProvider<int>((ref) => 0);

/// 当前孩子的年龄段（C90 期 2 第二批：**年龄段跟孩子走**，玄参拍板）。
///
/// 孩子端档位读取**单点**（专注页 / 花园页 / 商店页）：有当前孩子档案 → 档案
/// `ageTier`；无档案（AccountService 桩 / 未初始化）→ 回退全局 settings 单行
///（= 隔离前行为，测试 fake settings 照常生效）。家长端全局口径仍读
/// [settingsProvider]。watch [childProfileRevisionProvider] —— 家长改档 / 切孩子
/// 后自动重算。
final childAgeTierProvider = FutureProvider.autoDispose<AgeTier>((ref) async {
  ref.watch(childProfileRevisionProvider);
  final AccountService account = ref.watch(accountServiceProvider);
  try {
    // 🔴 有界等待（Q-E 先例）：档案源不可用 → 超时回退 null 落全局 settings 兜底。
    final ChildProfile? profile =
        await account.currentProfile().timeout(kChildProfileReadTimeout);
    if (profile != null) return profile.ageTier;
  } catch (_) {
    // 档案源不可用 → 落下方全局 settings 兜底。
  }
  return (await ref.watch(settingsRepositoryProvider).getSettings()).ageTier;
});

/// 周阳光池服务（§3.2 / §4.1）：取/建/重置周池；C90-C 同日二次修订起注入
/// [AccountService] —— 周池预算按当前孩子年级默认值派生（300/600/不限）。
final weeklyPoolServiceProvider = Provider<WeeklyPoolService>((ref) =>
    WeeklyPoolService(
        ref.watch(weeklyPoolRepositoryProvider),
        ref.watch(settingsRepositoryProvider),
        ref.watch(trackingRepositoryProvider),
        account: ref.watch(accountServiceProvider)));

/// 经济数据修订号（M2 家长-孩子同步）。
///
/// 任何会改变孩子端经济展示的操作成功后自增：孩子端兑换、家长端核销、家长端拒绝。
/// 孩子端商店页的缓存 `FutureProvider`（storeLoad / storeBalance）`watch` 本值，
/// 修订号一变即重算 —— 否则家长端处理完返回孩子端，商店仍显示旧缓存
/// （待核销总额不变、卡片仍停在「待家长核销」禁用态），即真机 BUG「拒绝后不同步」。
///
/// 🔴 许愿树（A-T03）：本总线**复用、不另建**。[wishOrchestrationServiceProvider]
/// 的 `onChanged` 在愿望写入成功后 `state++`；孩子端通过外壳首帧 / didPopNext
/// 的定向通知读取新数据（不订阅本总线，避免进度推进引发无意义全量重算），
/// 家长端今日页用 `listenManual` 订阅本总线刷新许愿树区块。
final economyRevisionProvider = StateProvider<int>((ref) => 0);

/// 阳光余额（随 [economyRevisionProvider] 自动重算；花园页左上角胶囊展示用）。
///
/// 余额任何变化（养护扣费、家长赠予、兑换核销）都会自增经济修订号，本 Provider 随之
/// 重算，胶囊即时刷新，无需页面各自拉取。autoDispose：无胶囊展示时自动释放。
final sunlightBalanceProvider = FutureProvider.autoDispose<double>((ref) async {
  ref.watch(economyRevisionProvider);
  return ref.read(sunlightRepositoryProvider).balance();
});

/// C77 · 当前称号专属属性（花园 / 护眼 / 详情卡 / 演出 / 结算共用，单实例）。
///
/// = `perkOfLevel(levelOfMinutes(totalFocusMinutes))` —— **唯一来源**（设计 §3.4）；
/// 输入是**原始等级**（不是已结算等级 / SP 锚点）。
///
/// C80 · **门控反转（废止 C77 P4「免费 / 买断一致」）**：`watch` [entitlementProvider]，
/// free 档**短路**回 [PlantPerk.none]（不查库），premium 档才按等级累积取属性。
/// 购买成功写 [entitlementProvider]（StateProvider），本 Provider 已 watch 之 → 自动重算，
/// 详情卡 / 花园等消费方零回调代码即刷新。随 [economyRevisionProvider]
/// （跨页刷新总线）重算：专注结算 / 升级后回到花园即拿到新属性。
///
/// ⚠️ 性能（Q-J）：`totalStats()` 全量取行内存求和；花园单株动作各读一次可接受，
/// 批量路径（一键）由页面**只读一次**后经 `PlantGrowthService` 参数下发（§5.2）。
final currentPlantPerkProvider = FutureProvider<PlantPerk>((ref) async {
  ref.watch(economyRevisionProvider);
  // C80 门控：免费档安全默认 = 无属性（异常回退 none ≡ 免费语义，双重一致）。
  if (!featureAllowedFor(
      FeatureKey.titlePerks, ref.watch(entitlementProvider).tier)) {
    return PlantPerk.none;
  }
  // 🔴 有界等待（Q-E）：仓储不可用 / 极慢 → 超时回退 [PlantPerk.none]，
  // 绝不把「读属性」变成会挂住 UI 流程（护眼奖励 / 结算展示）的 await。
  try {
    final stats = await ref
        .read(focusRepositoryProvider)
        .totalStats()
        .timeout(kPlantPerkProviderTimeout);
    return perkOfLevel(levelOfMinutes(stats.totalFocusMinutes));
  } catch (_) {
    return PlantPerk.none;
  }
});

/// 兑换编排服务（§3.2 / §4.1–4.3）：submit / verify / releaseQueue / pendingList。
final redemptionOrchestrationServiceProvider =
    Provider<RedemptionOrchestrationService>(
        (ref) => RedemptionOrchestrationService(
              reward: ref.watch(rewardRepositoryProvider),
              pools: ref.watch(weeklyPoolServiceProvider),
              ledger: ref.watch(sunlightRepositoryProvider),
              tracking: ref.watch(trackingRepositoryProvider),
              account: ref.watch(accountServiceProvider),
              settings: ref.watch(settingsRepositoryProvider),
            ));

/// 植物养成服务（M3 T02）：种植 / 浇水 / 施肥 / 救回 / 扩容 / 计时成长。
///
/// 与经济账本同源（[SunlightRepository.append]），植物消耗 / 退款可追溯对账。
///
/// 成株后循环玩法 Batch 1：额外注入 [BloomRewardRepository]（开花奖励 × 碎片解锁 ×
/// 第二段待收集队列）；`onEconomyChanged` 在发放开花 / 第二段奖励后自增 `economyRevisionProvider`
/// 刷新孩子端经济展示（域层不直接依赖 Riverpod）。
final plantGrowthServiceProvider = Provider<PlantGrowthService>(
  (ref) => PlantGrowthService(
    plants: ref.watch(plantRepositoryProvider),
    focus: ref.watch(focusRepositoryProvider),
    ledger: ref.watch(sunlightRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    bloomRewards: ref.watch(bloomRewardRepositoryProvider),
    // C90 期 2：扩容档位判定（年龄段）跟当前孩子走（可选注入，域单测零改动）。
    account: ref.watch(accountServiceProvider),
    // 阶段 4 域层防线：花盆扩容按档位上限（免费 4 / 买断 12），防绕过 UI 顶满。
    entitlement: ref.watch(entitlementServiceProvider),
    onEconomyChanged: () => ref.read(economyRevisionProvider.notifier).state++,
  ),
);

// ── 花园守卫 · 向日葵守卫者（第二批：存储层 + 领域服务层）─────────────────
//
// 🔴 三条惰性铁律（同 [focusLevelStoreProvider] / 付费墙阶段既有纪律）：
//   1. Provider 函数体只在**首次 read** 时执行，此处仅「登记如何构造」；
//   2. 不在 build 路径同步 await 任何 prefs / DB（本段全部是同步 `Provider`，
//      构造出来的服务也只在被调用时才去读 prefs / 账本）；
//   3. `sharedPreferencesProvider` 必须在 main 中 override —— 惰性才能保证
//      未初始化时不会提前读它。
//
// 第二批**只注册服务，不接线任何 UI**（今日页 / 花园页的胶囊与 buff chip 是第三批）。

/// 守卫当日状态存储（`SharedPreferences`，键 = `guard_day_state_v2_<childId>`）。
///
/// 🔴 必须带 childId 后缀：prefs 是设备级、守卫数据是 childId 级，
/// 不带后缀会让「A 的小偷出现在 B 的今日页、A 的浇水券被 B 用掉」。
final guardStateStoreProvider = Provider<GuardStateStore>(
  (ref) => GuardStatePrefsStore(ref.watch(sharedPreferencesProvider)),
);

/// 持久守卫能量余额（键 = `guard_energy_v1_<childId>`）。
///
/// 🔴 与当日状态存储**分开注册**：`expire()` clear 当日状态键时，
/// 攒下的能量必须原样留下（玄参 v0.3 验收反馈 3）。
final guardEnergyStoreProvider = Provider<GuardEnergyStore>(
  (ref) => GuardEnergyPrefsStore(ref.watch(sharedPreferencesProvider)),
);

/// 守卫大招能量持久存储（键 = `guard_ultimate_v1_<childId>` + 独立去重键）。
///
/// 🔴 与 [guardEnergyStoreProvider] **分开注册**：旧入场券能量与大招能量
/// 物理隔离（口径 1 / C3 / 架构 §8-S1），schemaVersion 恒 32。
final guardUltimateEnergyStoreProvider = Provider<GuardUltimateEnergyStore>(
  (ref) => GuardUltimateEnergyPrefsStore(ref.watch(sharedPreferencesProvider)),
);

/// 守卫大招能量服务（累计落库 + 释放扣格，串行闸门 + sessionId 幂等）。
///
/// 可选注入到 [sunlightServiceProvider] 作累计 writer；释放时由场景卡经
/// `spendCell()` 扣 1 格。domain 零权益命名空间（门控判定在 shared 层）。
final guardUltimateServiceProvider = Provider<GuardUltimateService>(
  (ref) => GuardUltimateService(
    store: ref.watch(guardUltimateEnergyStoreProvider),
    childId: () => ref.read(accountServiceProvider).childId,
  ),
);

/// 大招能量可监听流：专注结算 credit / 释放 spend 后即时发射 ⇒ 能量条即时刷新
/// （P0-03②，无需重启页面）。孩子端 `ref.watch` 本 provider 只拿实体 + bool。
final guardUltimateEnergyProvider = StreamProvider<UltimateEnergy>(
  (ref) => ref.watch(guardUltimateServiceProvider).watchEnergy(),
);

/// 今日券服务（**券的唯一生效口**：券 → `PlantPerk` 的减免只经这里产出）。
///
/// 页面**禁止**内联 `-1` / 「归零」；🔴 B13.20：免费券改「前 N 次免费、批量按
/// 盆计数」——批量确认卡与实扣由 [GuardVoucherService.overlaySequenceFor] /
/// [GuardVoucherService.recordConsumed] 按额度逐盆算准，总额度仍由 quota 钳死。
final guardVoucherProvider = Provider<GuardVoucherService>(
  (ref) => GuardVoucherService(
    store: ref.watch(guardStateStoreProvider),
    childId: () => ref.read(accountServiceProvider).childId,
  ),
);

/// 守卫编排服务（能量派生 / 结算 / 领取 / 跨天过期）。
///
/// 依赖全部是**接口**或已有服务：账本、专注、植物仓储 + [PlantGrowthService]
/// （成长扣减的唯一落地口 `raidGrowth`）。本服务是**唯一**允许写守卫账本的
/// 方法集合（`guard_pay` / `guard_win` / `guard_stolen` 三种 refType）。
final guardServiceProvider = Provider<GuardService>(
  (ref) => GuardService(
    store: ref.watch(guardStateStoreProvider),
    energyStore: ref.watch(guardEnergyStoreProvider),
    ledger: ref.watch(sunlightRepositoryProvider),
    focus: ref.watch(focusRepositoryProvider),
    plants: ref.watch(plantRepositoryProvider),
    growth: ref.watch(plantGrowthServiceProvider),
    childId: () => ref.read(accountServiceProvider).childId,
    // 🔴 B13.5 付费掉落：掉落档位按权益分层（免费 50% 无券 / 付费 100% 出券）。
    // 读 `entitlementProvider`（UI 门控唯一来源，默认 free；调试「会员模式」
    // 开关也写它 ⇒ Debug 下可直接预览付费掉率）。read 不 watch：权益变化
    // 不重建服务，下次 resolve 自然取新值。
    isPremium: () => ref.read(entitlementProvider).isPremium,
    // 🔴 Guard-B13.11：高级宝箱的碎片 / 种子发放端口（账户级藏品）。
    // `GuardService` 是该仓储在守卫链路上的**唯一调用者**（表现层不得直摸）。
    // 漏注入 = 高级宝箱的碎片与种子静默丢失，故 production 装配必须给出。
    bloomRewards: ref.watch(bloomRewardRepositoryProvider),
  ),
);

/// 专注报告服务（M3 T04）：周/日专注分布、有效专注日、稳定性趋势（本地聚合）。
final focusReportServiceProvider = Provider<FocusReportService>(
  (ref) => FocusReportService(focus: ref.watch(focusRepositoryProvider)),
);

/// 本地数据清除服务（M3 T03，§10.4 C5 合规删除入口）。
///
/// 一键删除全部本地数据：Drift 全表 + 系统安全区 PIN + SharedPreferences。
final dataManagementServiceProvider = Provider<DataManagementService>(
  (ref) => DataManagementService(
    db: ref.watch(appDatabaseProvider),
    secure: ref.watch(secureStoreProvider),
    prefs: ref.watch(sharedPreferencesProvider),
  ),
);

/// 任务打卡服务（M4，§4.4 / §4.5）：打卡即刻发阳光，按当日累计过软顶只补差额。
final taskCheckInServiceProvider = Provider<TaskCheckInService>(
  (ref) {
    // A-T03：愿望任务能力探测（测试 Fake 未实现 ⇒ null ⇒ 走既有成长路径）。
    final TaskRepository tasks = ref.watch(taskRepositoryProvider);
    final WishTaskReadBridge? wishTasks =
        tasks is WishTaskReadBridge ? tasks as WishTaskReadBridge : null;
    final WishFocusSettlementWriter? wishWriter =
        tasks is WishFocusSettlementWriter
            ? tasks as WishFocusSettlementWriter
            : null;
    return TaskCheckInService(
      tasks: tasks,
      ledger: ref.watch(sunlightRepositoryProvider),
      focus: ref.watch(focusRepositoryProvider),
      settings: ref.watch(settingsRepositoryProvider),
      wishTasks: wishTasks,
      wishFocusWriter: wishWriter,
      onWishEvent: (String wishId, WishEventKind kind, DateTime now) {
        // 同步入队即可：编排服务内部有自己的串行闸门。
        unawaited(ref.read(wishOrchestrationServiceProvider).emitCrossEndEvent(
              wishId: wishId,
              kind: kind,
              now: now,
            ));
      },
      onWishCheckInVerified: (Task task, CheckIn checkIn, DateTime now) =>
          ref.read(wishOrchestrationServiceProvider).registerCheckIn(
                wishId: task.wishId ?? '',
                checkIn: checkIn,
                task: task,
                now: now,
              ),
    );
  },
);

// ── 许愿树（A-T02）· 领域装配 ──────────────────────────────────────────────
//
// 🔴 档位 -> bool 的翻译**只**发生在 DI：领域层用 `bool Function() isPremium`，
//    不出现 Entitlement / FeatureKey（权益命名空间守卫零命中）。
// 🔴 挂载位阶梯的唯一实现在 `entitlement_matrix.dart`，本层只提供 bool 入参。

/// 许愿仓储（当前孩子过滤在 local 实现内部完成）。
final wishRepositoryProvider = Provider<WishRepository>(
  (ref) => WishLocalRepository(ref.watch(appDatabaseProvider),
      account: ref.watch(accountServiceProvider)),
);

/// 愿望任务读侧能力扩展：与 `taskRepositoryProvider` 同一个实例（零重复映射）。
final wishTaskRepositoryProvider = Provider<WishTaskRepository>(
  (ref) => ref.watch(taskRepositoryProvider) as WishTaskRepository,
);

/// 切孩子时让权威等级 provider 重算（A-T03 的 `wish_state.dart` 是冻结接线层，
/// 不能在其中加 `childProfileRevisionProvider` watch；改由 DI 侧监听触发）。
///
/// `ref.listen` 只在 build 注册、回调在变更时执行 ⇒ 不在 UI build 期间写状态。
final wishFocusLevelChildSwitchBridgeProvider = Provider<void>((ref) {
  ref.listen<int>(childProfileRevisionProvider, (_, __) {
    ref.invalidate(currentFocusLevelProvider);
  });
});

/// 专注等级**同步读口**（供纯 Dart 领域层的 `int Function() focusLevelOf` 读取）。
///
/// 🔴 不再是一个永远没人写的 `StateProvider<int>`（那是「Lv7 只能挂 1 个」的根因），
///    而是直接派生自权威 [currentFocusLevelProvider] 的已结算值。徽标等级
///    （`wishBadgeProvider.focusLevel`）、徽标额度（`service.currentWishSlotQuota()`）
///    与提交额度（`createWish` 闸门）三者共用同一个数据源 ⇒ 从构造上保证
///    「显示额度 == 提交额度」。仓储异常 / 首帧未结算时回退 0（安全兜底）。
final wishFocusLevelProvider = Provider<int>((ref) {
  ref.watch(wishFocusLevelChildSwitchBridgeProvider);
  return ref.watch(currentFocusLevelProvider).valueOrNull ?? 0;
});

/// 档位布尔翻译（read 不 watch：权益切换不重建领域服务）。
final wishPremiumProvider = Provider<bool>(
  (ref) => ref.watch(entitlementProvider).isPremium,
);

/// 许愿树编排服务：所有愿望状态写入 / 额度闸门 / 跨孩子守卫的唯一入口。
final wishOrchestrationServiceProvider = Provider<WishOrchestrationService>(
  (ref) => WishOrchestrationService(
    wishes: ref.watch(wishRepositoryProvider),
    wishTasks: ref.watch(wishTaskRepositoryProvider),
    account: ref.watch(accountServiceProvider),
    tracking: ref.watch(trackingRepositoryProvider),
    onChanged: () => ref.read(economyRevisionProvider.notifier).state++,
    idFactory: () => const Uuid().v4(),
    isPremium: () => ref.read(wishPremiumProvider),
    focusLevelOf: () => ref.read(wishFocusLevelProvider),
  ),
);

// ── P0 · A App 总时长防沉迷（§6.1）──────────────────────────────────

/// App 总使用时长控制器（娱乐 tab 前台计时 + 到顶判定；见 [AppUsageController]）。
final appUsageControllerProvider =
    NotifierProvider<AppUsageController, AppUsageState>(AppUsageController.new);

/// 纪念册服务（P0 · B）：花园周快照 / 里程碑 / 夸夸语录送达埋点（零接口变更）。
final memoirServiceProvider = Provider<MemoirService>(
  (ref) => MemoirService(
    ref.watch(trackingRepositoryProvider),
    ref.watch(plantRepositoryProvider),
  ),
);

/// 奖励物美术资源清单（玄参 2026-09-27「奖励物图标化」）。
///
/// 用 `AssetManifest.loadFromAssetBundle` + `listAssets()` 判定资源是否存在
/// （**不要用 `AssetManifest.json`**——Flutter 3.7+ 不再生成该文件）。返回的字符串集合
/// 供 [`resolveRewardAsset`] 判断「`assets/rewards/*.png` 是否可用」；不可用时 UI 一律
/// 回退内置 `Icons`（阳光 / 碎片 / 种子 / 礼包）。加载失败（如测试无资源）返回空集，不抛。
final rewardAssetsProvider = FutureProvider<Set<String>>((ref) async {
  try {
    final AssetManifest manifest =
        await AssetManifest.loadFromAssetBundle(rootBundle);
    return manifest.listAssets().toSet();
  } catch (_) {
    return <String>{};
  }
});

// ── C74 · 专注等级（§5.24）：已结算等级存储 + 结算服务 ──────────────────────
//
// 🔴 两条 lazy 铁律（付费墙阶段既有的 Provider 纪律，本功能沿用）：
//   1. Provider 函数体只在**首次 read** 时执行，此处仅「登记如何构造」；
//   2. 不在 build 路径同步构造对象（尤其不碰 SharedPreferences 的异步读取）。

/// 「已结算到的最高等级」存储（SharedPreferences 实现，同 C14 防沉迷先例）。
///
/// ⚠️ 惰性：`sharedPreferencesProvider` 必须在 main 中 override，若不惰性会在
/// 未初始化的 ProviderScope 里提前读。
final focusLevelStoreProvider = Provider<FocusLevelSettledStore>(
  (ref) => FocusLevelPrefsStore(ref.watch(sharedPreferencesProvider)),
);

/// 专注等级结算服务（纯 Dart 编排：SP + 阳光账本）。
///
/// 依赖向上指着 [focusLevelStoreProvider] / [sunlightRepositoryProvider]，
/// **不反向依赖**任何 presentation；id 生成注入 `Uuid().v4()`（domain 不引入插件）。
final focusLevelServiceProvider = Provider<FocusLevelService>(
  (ref) => FocusLevelService(
    ledger: ref.watch(sunlightRepositoryProvider),
    store: ref.watch(focusLevelStoreProvider),
    idFactory: () => const Uuid().v4(),
  ),
);

// ── 付费墙权益（2026 付费墙 · 阶段 1 技术底座）─────────────────────────────
//
// 🔴 三条铁律（否则会让现有 widget 测试集体抛异常 / 免费功能退化）：
//   1. 新增 Provider **必须惰性**：Riverpod Provider 的函数体在**首次 read 时**才执行，
//      此处只是「登记如何构造」，**绝不在 build 路径同步构造对象**。
//   2. `entitlementProvider` **默认值必须是 free**，且 IAP 完全不可用时**不得抛异常**。
//   3. 阶段 1 **不接线任何门控点**：门控矩阵全放开，故即便有人 watch 本 Provider，
//      行为也与今天一致。

/// 权益票据仓储（惰性：首次 read 才构造本地实现 + 安全区存储）。
final entitlementRepositoryProvider = Provider<EntitlementRepository>(
  (ref) => EntitlementLocalRepository(SecureEntitlementStore()),
);

/// 内购平台服务（惰性：`IapService.instance` 构造**不解析插件**，构造安全；
/// 首次 `loadProducts` / `buyLifetime` / `restore` 才惰性接入 StoreKit / Play Billing）。
final iapServiceProvider = Provider<IapService>(
  (ref) => IapService.instance,
);

/// 权益服务（惰性：判定实现纯逻辑，构造不触平台）。
///
/// 内存态默认 [Entitlement.free]；首次 [`EntitlementService.load`] 才读安全区票据。
/// 阶段 1 门控矩阵全放开，[`EntitlementService.can`] 对 free 亦返回 true。
/// 阶段 2 起注入 [`IapService`]（真实购买 / 恢复链路；失败仍安全退回 free）。
final entitlementServiceProvider = Provider<EntitlementService>(
  (ref) => MatrixEntitlementService(
    repository: ref.watch(entitlementRepositoryProvider),
    iap: ref.watch(iapServiceProvider),
  ),
);

/// 当前权益（UI 门控读取的唯一来源）。
///
/// **默认 [Entitlement.free]，构造即安全**——StateProvider 的初始函数只在首次
/// read 时求值，返回常量 free，不触任何平台 API、不会抛。购买 / 恢复成功后由
/// 上层置为 premium（阶段 2 接线；阶段 1 恒为 free）。
final entitlementProvider = StateProvider<Entitlement>(
  (ref) => Entitlement.free,
);

/// 🐞 **仅 Debug 调试用**：模拟「已解锁」开关（release 不显示、不参与任何业务判定）。
///
/// 用途仅为真机预览付费内容（月 / 年报告、热力图、深度报告），**不落库、不写票据**，
/// 重启 App 即失效；`main.dart` 冷启动 `hydrateEntitlement` 会按真实票据覆盖。
///
/// 为什么单独一个 Provider 而不直接改 [entitlementProvider]：调试开关需要自带
/// **可回读的布尔值**给 UI 开关控件（`SwitchListTile.value`），而
/// [entitlementProvider] 存的是实体快照；两者同源同向（见 [debugSetPremiumUnlock]），
/// 但语义分离后可避免「调试态」污染购买链路的票据来源判断。
final StateProvider<bool> debugPremiumUnlockProvider =
    StateProvider<bool>((ref) => false);

/// 调试解锁的假票据产品号（一眼可辨，便于真机上排查「为什么我解锁了」）。
const String kDebugSimulatedProductId = 'debug.simulated.unlock';

/// 🐞 **仅 Debug**：切换「会员模式」（写内存态 [entitlementProvider] + 领域层
/// 内存态，**不落库、不写票据**）。
///
/// [enabled] 为 `true` → 记一个 `productId: [kDebugSimulatedProductId]` 的假票据；
/// 为 `false` → 回 [Entitlement.free]。
///
/// 🔴 本函数是「调试态 → 权益态」的**唯一转换点**：UI 侧（`DebugUnlockSwitch`）
/// 只碰 [debugPremiumUnlockProvider] 与本函数，故调试控件文件内零权益标识符
/// （`test/qa/entitlement_gate_guard_test.dart` 守卫仍紧）。
///
/// ## F142：必须同时覆盖**两个**内存源，否则「看着是会员，一按就被打回」
///
/// 权益态有**两个独立内存源**：
///  1. [entitlementProvider] —— **UI 层**判定（按钮亮不亮、报告段取不取数据）；
///  2. [`MatrixEntitlementService`] 的私有 `_current` —— **领域层**判定
///     （`can()` / `quotaOf()`，如 `PlantGrowthService.expandPot` 的花盆容量上限）。
///
/// 旧实现只写 ①，于是花园扩容按钮亮着，一按却被域层按 free 的 4 盆上限拒绝。
/// 现在补上 ②（经 [DebugEntitlementOverride] 能力接口），两源同向。
void debugSetPremiumUnlock(WidgetRef ref, bool enabled) {
  _applyDebugPremiumMode(
    enabled: enabled,
    setSwitchState: (bool next) =>
        ref.read(debugPremiumUnlockProvider.notifier).state = next,
    setEntitlement: (Entitlement next) =>
        ref.read(entitlementProvider.notifier).state = next,
    readService: () => ref.read(entitlementServiceProvider),
  );
}

/// 🐞 **仅 Debug**：[debugSetPremiumUnlock] 的 [ProviderContainer] 版本。
///
/// 语义与 [debugSetPremiumUnlock] **逐字节一致**，只是取 state 的入口从
/// [WidgetRef] 换成 [ProviderContainer] —— 供纯 Dart 上下文与 widget 测试调用
/// （真实入口用例 `test/m3/f142_premium_mode_switch_test.dart` 用它开开关）。
void debugSetPremiumUnlockIn(ProviderContainer container, bool enabled) {
  _applyDebugPremiumMode(
    enabled: enabled,
    setSwitchState: (bool next) =>
        container.read(debugPremiumUnlockProvider.notifier).state = next,
    setEntitlement: (Entitlement next) =>
        container.read(entitlementProvider.notifier).state = next,
    readService: () => container.read(entitlementServiceProvider),
  );
}

/// [debugSetPremiumUnlock] / [debugSetPremiumUnlockIn] 的共用实现。
///
/// 用三个回调抽掉「从哪里取 state」的差异，保证两个公开入口**只有一份逻辑**，
/// 不会出现「widget 入口修了、container 入口忘了修」的孪生漂移。
void _applyDebugPremiumMode({
  required bool enabled,
  required void Function(bool next) setSwitchState,
  required void Function(Entitlement next) setEntitlement,
  required EntitlementService Function() readService,
}) {
  final Entitlement target = enabled
      ? Entitlement.lifetime(
          acquiredAt: DateTime.now(),
          productId: kDebugSimulatedProductId,
        )
      : Entitlement.free;

  // ① 开关布尔值（UI 控件回读）。
  setSwitchState(enabled);

  // ② UI 层权益快照。
  setEntitlement(target);

  // ③ 领域层内存态（F142 修复点）。
  //
  // 用 `is` 做**能力探测**而非要求所有实现都加方法：测试里的 Fake
  // （`implements EntitlementService`）不需要实现新接口也能编译；
  // 不实现 → 判定为「无调试能力」，静默跳过（生产路径不受影响）。
  final EntitlementService service = readService();
  if (service is DebugEntitlementOverride) {
    // ⚠️ 必须显式 down-cast：Dart 的 `is` 只在「被测类型是声明类型的子类型」时
    // 才做类型提升，而 [DebugEntitlementOverride] 与 [EntitlementService] 是
    // **平级的两条接口**（谁也不是谁的子类型）→ 不 cast 直接调会编译报
    // `undefined_method`（F142 首次实现即踩）。
    (service as DebugEntitlementOverride).debugOverrideCurrent(target);
  }
}

// ── App 内支付宝（Android 官网直供版）· 2026-11-28 ─────────────────────────
//
// 🔴 继续沿用付费墙三条惰性铁律：Provider 函数体只在首次 read 时执行；构造不触平台；
//    既有 Provider（尤其 entitlementServiceProvider 装配）一字不动。
// 🔴 本段只在 Android 分支被 UI read；iOS 测试宿主即便误 read 也只构造纯 Dart 对象，
//    AlipayBridge 的 Platform.isAndroid 硬门控保证不触碰任何支付宝原生符号。

/// 下单 / 领取 HTTP 客户端（惰性；构造只建 `http.Client`，不发请求）。
final Provider<AlipayApi> alipayApiClientProvider = Provider<AlipayApi>(
  (ref) => AlipayApiClient(),
);

/// pending 凭据安全区存储（惰性；构造只建 `FlutterSecureStorage` 包装，不读写）。
final Provider<PendingOrderStore> pendingOrderStoreProvider =
    Provider<PendingOrderStore>(
  (ref) => PendingOrderStoreImpl(),
);

/// 支付宝唤起桥（惰性；`AlipayBridge` 构造不触 MethodChannel 调用）。
final Provider<AlipayPayBridge> alipayPayBridgeProvider =
    Provider<AlipayPayBridge>(
  (ref) => AlipayBridge(),
);

/// 六态编排控制器（惰性；全部依赖都是上面的抽象端口 + 既有激活能力）。
///
/// 激活能力用 `is RedeemCodeActivator` 探测（与付费页 `_activateWithCode` 同款）：
/// 测试里只实现 `EntitlementService` 的 Fake 自动降级为 no-op，编译 / 运行都不受影响。
final Provider<AlipayUnlockController> alipayUnlockControllerProvider =
    Provider<AlipayUnlockController>((ref) {
  final EntitlementService service = ref.watch(entitlementServiceProvider);
  final RedeemCodeActivator activator = service is RedeemCodeActivator
      ? service as RedeemCodeActivator
      : const _NoOpRedeemCodeActivator();
  return AlipayUnlockController(
    api: ref.watch(alipayApiClientProvider),
    pending: ref.watch(pendingOrderStoreProvider),
    bridge: ref.watch(alipayPayBridgeProvider),
    activator: activator,
  );
});

/// 吊销名单 HTTP 源（惰性；与下单客户端各自独立的轻量 `http.Client`）。
///
/// 单独登记为 `RevokedSerialSource` 而不是复用 `alipayApiClientProvider`：
/// 测试可用 `overrideWithValue` 注入假源，且不必给 `AlipayApi` 端口加方法
/// （29 个 Fake 实现零编译影响）。
final Provider<RevokedSerialSource> revokedSerialSourceProvider =
    Provider<RevokedSerialSource>(
  (ref) => AlipayApiClient(),
);

/// 吊销服务：仓储适配 → 只走 `EntitlementRepository.clear()`（四键安全区，
/// 绝不 `deleteAll()`）；刷新同时覆盖 UI 快照与领域层两个内存源。
final Provider<RevocationSyncService> revocationSyncServiceProvider =
    Provider<RevocationSyncService>((ref) {
  return RevocationSyncService(
    source: ref.watch(revokedSerialSourceProvider),
    store: _RevocableTicketStoreAdapter(
      ref.watch(entitlementRepositoryProvider),
    ),
    refresh: () async {
      await ref.read(entitlementServiceProvider).refresh();
      // 与 `debugSetPremiumUnlock(ref, false)` 同一套三写：开关 / UI 快照 / 领域层。
      ref.read(debugPremiumUnlockProvider.notifier).state = false;
      ref.read(entitlementProvider.notifier).state = Entitlement.free;
    },
  );
});

/// 吊销服务 ↔ 权益仓储的窄适配（只暴露序号读取与 clear 两件事）。
class _RevocableTicketStoreAdapter implements RevocableTicketStore {
  const _RevocableTicketStoreAdapter(this._repository);

  final EntitlementRepository _repository;

  @override
  Future<int?> readRedeemSerial() async {
    try {
      final current = await _repository.read();
      return current.redeemSerial;
    } catch (_) {
      return null; // 读不到票据 ⇒ 视作无票据，绝不影响解锁。
    }
  }

  @override
  Future<void> clear() => _repository.clear();
}

/// 无激活能力的降级实现（仅测试 Fake 服务命中；生产恒走 `MatrixEntitlementService`）。
class _NoOpRedeemCodeActivator implements RedeemCodeActivator {
  const _NoOpRedeemCodeActivator();

  @override
  Future<RedeemActivationResult> activate(String code) async =>
      RedeemActivationResult.failed;
}
