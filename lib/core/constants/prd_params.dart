library prd_params;

/// 《向日葵专注 SunFocus》PRD 参数单点（防孪生）。
///
/// 总纪律（口径裁定表 v1 总纪律 #2）：所有可调数值集中于此，逐条注释对应
/// PRD / 裁定 节号。任何文件出现第二个相同含义的字面量即为缺陷。
/// 口径巡检清单（MVP执行规划_v2 §7）数字全部须来自本文件。
///
/// 冲突裁决优先级：MVP执行规划_v2 > 口径裁定表_v1 > 开发计划 v1.0 > 验证计划 > PRD v2.0。

// ───────────────────────────────────────────────────────────────────────────
// C3「有效专注」同名不同义：两个不同用途的常量，不互相引用、不出现字面量 5/15/0.9
// ───────────────────────────────────────────────────────────────────────────

/// WFD：一个有效专注日（验证计划 §3.3 / PRD §8.3 北极星口径）
const int kValidFocusMinutes = 15;

/// 单次有效专注门槛（C3：§6.2；实际专注 < 5 分钟记 shortAborted、无产出）。
/// 与 [kValidFocusMinutes]=15 不互引、不共用——前者是「一次专注」下限，后者是「一天」口径。
const int kMinFocusMinutes = 5;

/// WFD：完成率门槛（同上）。completion_rate = actual_focus_min / duration_setting
const double kCompletionRateThreshold = 0.90;

// ───────────────────────────────────────────────────────────────────────────
// C5 免确认（自动放行）—— 🔴 **C90-C 全删**（玄参 2026-10-18 拍板「此功能早已明确不要」）
//
// 原口径（月/周自动放行双条件、单笔阈值 130/50、天花板 100/40、池 × 25%）
// 已整体删除：`kAutoApproveMaxCost*` / `kAutoApproveCapCeiling*` /
// `kAutoApprovePoolRatio` 常量与 `capFor` / `autoApprovePoolCap` /
// `WeeklyPoolService.autoApproveCap` 一并移除，兑换一律由家长显式核销。
// ⚠️ `redemption_requests.auto_approved` 列**保留但废弃**（不再写 true，读方按恒
// false 处理；列删除不值得单独迁移，见 tables.dart 注释）。
// ⚠️ settings 表历史列 `auto_confirm_single_high/low` / `auto_confirm_monthly_pct`
// 同为遗留列（无业务消费点），默认值改为裸字面量冻结、注释标废弃，不随本批删列。
// ───────────────────────────────────────────────────────────────────────────

/// 周阳光池默认预算 · 低年级（**C90-C 修订**（玄参 2026-10-18 拍板）：160 → 200；
/// **同日二次修订（玄参）**：200 → **300** 阳光/周）
const int kPoolBudgetDefaultLow = 300;

/// 周阳光池默认预算 · 中年级（**C90-C 修订**：中年级不再沿用低档值，独立为 400；
/// **同日二次修订（玄参）**：400 → **600** 阳光/周）
const int kPoolBudgetDefaultMid = 600;

/// 周阳光池「**默认不设上限**」哨兵（**C90-C 修订**，玄参 2026-10-18 拍板）。
///
/// 高年级（13 岁及以上）建档时周池**不预置额度**：`WeeklyPool.budget` 取本值（0），
/// 兑换只受阳光余额约束（不判超池）。
/// ⚠️ **同日二次修订（玄参 2026-10-18）**：家长端「本周阳光预算」卡的手动设额
/// 输入控件（50–500）**已整块删除**，预算完全按年级默认值走，不再有编辑路径；
/// 原 [kWeeklyPoolBudgetMin] / [kWeeklyPoolBudgetMax] 区间常量一并移除（死代码清理）。
/// 判定单点：`RedemptionService.decide` 与编排层在 `budget > kWeeklyPoolBudgetUnlimited`
/// 时才做超池判断，`<= 0` 一律视为不限额（该守卫逻辑不变）。
const int kWeeklyPoolBudgetUnlimited = 0;

/// 月度池可调下限（PRD §4.8 E9：100–1,200）
const int kMonthlyPoolMin = 100;

/// 月度池可调上限（PRD §4.8 E9：100–1,200）
const int kMonthlyPoolMax = 1200;

// ───────────────────────────────────────────────────────────────────────────
// 口径巡检清单其它数字（预留，供 M1+ 引用，避免裸字面量；S1–S3 暂不全部使用）
// ───────────────────────────────────────────────────────────────────────────

/// 成长奖励（成长项打卡）的**每日阳光上限**。
///
/// 玄参 2026-09-23 拍板：成长奖励**不占专注额度**，单独封顶。
///
/// 背景（口径变更，勿按旧文档理解）：此前专注与成长奖励共用一个「分段软顶」
/// （0–60 全额 / 60–90 计 50% / 90–110 计 20% / 硬顶 79），导致**专注拿满当天，
/// 孩子所有成长打卡奖励被挤成 0**，与「成长奖励不算在内」正好相反。本次同时：
///   · 专注侧**取消分段打薄**，改为 1 分钟 = 1 阳光，仅由年段日上限硬截断
///     （见 [kDailyFocusCapLow] / [kDailyFocusCapMid] / [kDailyFocusCapHigh]）；
///   · 成长奖励侧改为**按自身当日累计净额**直接封顶本值，与专注、家长赠予互不影响。
///
/// 取值沿用原软顶硬顶 79，保持奖励力度连续（不改数值，只改作用范围）；
/// 现已在该上限基础上**取整为 80**（见下条 2026-10-19 拍板），故实际生效值为 80。
///
/// **2026-10-19 玄参拍板 79 → 80**：取整、不分阶段；仅调数值，封顶规则与作用范围不变
/// （仍只读 `task_checkin` 自身当日净额，仍与专注额度 / 家长赠予互不挤占）。
const double kTaskCheckinDailyCap = 80;

/// 有效专注成长速度系数（PRD §4.6 H2：当日有效专注 ≥15min → ×1.3，否则 ×1.0）
const double kGrowthFactorFocused = 1.3;

/// 夜间边界默认（PRD §6.1 H5：唯一值，默认 21:00，家长可放到 21:30–22:00）
const int kNightBoundaryDefaultHour = 21;

/// 夜间边界可调档位（[时, 分]）：默认 21:00，家长端设置页下拉选择（PRD §6.1）。
const List<List<int>> kNightBoundaryOptions = <List<int>>[
  <int>[20, 30],
  <int>[21, 0],
  <int>[21, 30],
  <int>[22, 0],
];

/// 每日专注上限（分钟）：低年段（6–8 岁）。
///
/// 玄参 2026-09-22 拍板把三档改为「年龄越大、上限越高」：低 60 / 中 90 / 高 120。
/// （原实现是低=中=90、高=60，即高年段反而更少；PRD §6.1 的旧值 60/90 已据此作废。）
const int kDailyFocusCapLow = 60;

/// 每日专注上限（分钟）：中年段（9–10 岁）。
const int kDailyFocusCapMid = 90;

/// 每日专注上限（分钟）：高年段（11–12 岁）。
const int kDailyFocusCapHigh = 120;

// ───────────────────────────────────────────────────────────────────────────
// M2 经济与商店核销 · 基础层常量（T-A，§0 D5 / C1 / D4）
// ───────────────────────────────────────────────────────────────────────────

/// Plan B 单孩子固定 childId（§7.6 单点；AccountService.currentChildId 返回）。
const String kChildIdDefault = 'single-child';

/// 待核销 48h 兜底提示时长（小时，D5）。≥ 该时长未核销展示兜底文案。
const int kPendingReminderHours = 48;

/// 待核销 48h 兜底文案（D5 原文）。
const String kPendingReminderText = '这次的阳光奖励还在等你确认哦～';

/// 冷却默认每周限领次数（D4：每奖励每周限领 1 次）。
const int kCooldownWeeklyDefault = 1;

// ───────────────────────────────────────────────────────────────────────────
// C90-C · 孩子头像（玄参 2026-10-18 拍板）：默认阳光，可选已种植植物物种。
// 存储单点：`child_profiles.avatar`（TEXT，默认 'sun'；schemaVersion 29 加列）。
// ───────────────────────────────────────────────────────────────────────────

/// 孩子头像 · 默认值（阳光 UI；`child_profiles.avatar` 列默认值）。
const String kChildAvatarSun = 'sun';

/// 未种植物种当选头像时的提示文案（玄参口径：置灰 + 小锁图标，**可点给提示**，
/// 绝不静默无反应）。
const String kChildAvatarLockedHint = '种下这种植物后可以选它当头像';

// ───────────────────────────────────────────────────────────────────────────
// M3 植物养成 / 家长赠予 常量（U1，数值直引 PRD §4.5 / §4.6；禁止裸字面量）
// ───────────────────────────────────────────────────────────────────────────

/// 家长阳光赠予 · 日上限（PRD §4.5：当日赠予 ≤ 20 阳光）。
const int kParentGiftDaily = 20;

/// 家长阳光赠予 · 月上限（PRD §4.5：当月赠予 ≤ 150 阳光）。
const int kParentGiftMonthly = 150;

/// 浇水消耗（M3 修订：**固定 5 阳光/次**，不再按年龄分档；口径由玄参大人 2026-09-21 拍板）。
const int kPlantWaterCost = 5;

/// 施肥消耗（M3 修订：**固定 10 阳光/次**，不再按年龄分档）。
const int kPlantFertilizeCost = 10;

/// 单株每日浇水次数上限（M3 修订：每天最多浇 3 次）。
const int kPlantWaterMaxPerDay = 3;

/// 单株每日施肥次数上限（M3 修订：每天最多施 1 次）。
const int kPlantFertilizeMaxPerDay = 1;

/// 两次浇水的最小间隔（分钟）：不能连续浇水（M3 修订）。
const int kPlantWaterIntervalMinutes = 30;

/// 花盆扩容基础价 · **梯度**（🔴 B13.23，玄参 2026-11-14 拍板）：
/// 「购买花盆不要 400 阳光了，太贵了……从 100 阳光开始，购买第 1、2 盆 100，
/// 第 3、4、5 盆 200，第 6、7、8 盆 300。定个梯度吧。」
///
/// 口径：**按购买序数**（花园默认 [kGardenPotCapacityDefault] = 4 盆起，
/// 买断档最多再购 8 盆到 12）—— 第 1、2 次购买 100 / 第 3~5 次 200 /
/// 第 6~8 次 300，与「购满 8 次 = 12 盆」严丝合缝。
/// 原「高年段 400 / 低年段 160」双常量随本裁定**退役**（梯度不分年段）；
/// 称号 Lv.35 的 −20 减免仍叠加、钳 0（见 `expandCostOf`）。
const int kPlantPotExpandCostTier1 = 100;

/// 花盆扩容基础价 · 第 3~5 次购买（B13.23 梯度，见 [kPlantPotExpandCostTier1]）。
const int kPlantPotExpandCostTier2 = 200;

/// 花盆扩容基础价 · 第 6~8 次购买（B13.23 梯度，见 [kPlantPotExpandCostTier1]）。
const int kPlantPotExpandCostTier3 = 300;

/// 第 [purchaseNo] 次购买（1-based，= 当前容量 − 默认 4 + 1，钳 ≥1）的
/// 扩容**基础价**（未叠称号减免）。购买序数超 8（防御分支）按 300 封顶。
int plantPotExpandBaseCost(int purchaseNo) {
  final int n = purchaseNo < 1 ? 1 : purchaseNo;
  if (n <= 2) return kPlantPotExpandCostTier1;
  if (n <= 5) return kPlantPotExpandCostTier2;
  return kPlantPotExpandCostTier3;
}

/// 救回按钮已取消（2026-09-23 玄参大人拍板）：枯萎后只能靠养护动作恢复，
/// 不再有付费救回。故 `kPlantReviveCostLow` / `kPlantReviveCostHigh` 已删除。

/// 未浇水触发枯萎的天数（PRD §4.6 H2：3 天未浇水 → wilting；
/// 玄参大人 2026-09-23 由 7 天收紧为 3 天）。
const int kPlantWiltDays = 3;

/// 枯萎恢复判定阈值（天）：wilting 持续超过此天数视为「重度枯萎」，需「3 浇 + 1 施」才能恢复；
/// 未满则浇水 1 次即可恢复（玄参大人 2026-09-23 拍板，替代原付费救回）。
const int kPlantWiltRecoverHardDays = 3;

/// 重度枯萎恢复所需浇水次数（自 wiltedAt 起在账本累计的 `plant_water` 条数）。
const int kPlantWiltRecoverHardWater = 3;

/// 重度枯萎恢复所需施肥次数（自 wiltedAt 起在账本累计的 `plant_fertilize` 条数）。
const int kPlantWiltRecoverHardFertilize = 1;

/// 枯萎后触发死亡的天数（PRD §4.6 H2：wilting 再 7 天 → dead）。
const int kPlantDeathDays = 7;

/// 死亡返还比例 —— **已废止**（玄参 2026-09-27 拍板「死亡全损」）。
///
/// 植株死亡**不退还任何资源**（阳光不退、碎片不退），故 `kPlantDeathRefundRate` 已删除。
/// 历史账本中 `plant_death_refund` 行只读、不再产生新行（见 `child_sunlight_history_page`）。
/// 取而代之的「首购优惠」不在此处：某物种（阳光价 > 0，如月光兰）**首次**获取按阳光价、
/// 之后一律按档位碎片价，判据为阳光账本 `plant_plant` + `refId=物种 id`（见领域层 `plantCost`）。

/// 花园初始花盆容量（PRD §4.6 / §3.1 settings.garden_pot_capacity 默认）。
const int kGardenPotCapacityDefault = 4;

/// 花园最大花盆容量（PRD §4.6 解锁上限）。
const int kGardenPotCapacityMax = 12;

/// 每阶段成长所需时长（小时）· 普通植物（§3.1 plant_species，V2）。
///
/// 玄参大人 2026-09-22 拍板：完全不养护正好 **30 天**长成 → 3 阶段 × 10 天 = 240 小时/阶段。
const double kPlantGrowthHoursPerStageDefault = 240.0;

/// 每阶段成长所需时长（小时）· 精品植物（legendary，如仙人掌，V2）。
///
/// 同批拍板：精品植物不养护 **60 天**长成 → 3 阶段 × 20 天 = 480 小时/阶段。
const double kPlantGrowthHoursPerStagePremium = 480.0;

/// 浇水固定进度增量（当前阶段 0..1，绝对比例，非「剩余比例」）。
/// 玄参大人 2026-09-22 改口径：每次 +1%，每天最多 [kPlantWaterMaxPerDay] 次 → 每天至多 +3%。
const double kPlantWaterProgressGain = 0.01;

/// 施肥固定进度增量（当前阶段 0..1，绝对比例）。
///
/// 玄参大人 2026-09-22 定为 +5%；**2026-09-25 调为 +3%** —— 原话「施肥增长 5% 的进度有点快」。
/// 每天最多 [kPlantFertilizeMaxPerDay] 次 → 每天 +3%。
const double kPlantFertilizeProgressGain = 0.03;

/// 真实时间自动成长缩放系数（V2 起 = 1.0，不再额外缓速）。
///
/// 旧值 0.2 是为了压住「24 小时/阶段」带来的秒开花；V2 里
/// [kPlantGrowthHoursPerStageDefault] / [kPlantGrowthHoursPerStagePremium] 已经是
/// 「不养护也要 N 天长成」的**真实目标时长**，故不再额外缩放。
/// 每天最大推进 = 自动 24h/240h = 10% + 养护（3×1% + 3%）= 6% → 16%/阶段·天，
/// 勤快养护可把 30 天缩短到约 19 天（2026-09-25 施肥 5%→3% 后由 18%/17 天调整）。
const double kPlantAutoGrowthScale = 1.0;

/// 成长进度浮点容差（判定「本阶段长满 1.0」时允许的下限误差）。
///
/// `24h / 240h` 累加 10 次在 IEEE754 下是 0.9999999999999999 而非 1.0，严格
/// `>= 1.0` 会把「正好 10 天一阶段 / 30 天长成」推成 11 天 / 31 天。故用 1e-9
/// 容差判定，跨阶段时把残留的 -1e-16 归零。
const double kGrowthEpsilon = 1e-9;

/// 花期时长（天）：成株盛开后保持「盛开」状态的天数（玄参大人 2026-09-23 拍板循环玩法）。
///
/// 自然逻辑：盛开不能一直保持，花期结束后花朵凋谢、退回成株(growing)，
/// 由时间（自动成长）或养护（浇水/施肥）把进度重新养满后再度盛开。
/// 调小→花谢更快、循环更频；调大→花保持更久。
const int kBloomDurationDays = 3;

/// 花谢后进度回落下限（0..1）：花朵凋谢时 growthProgress 回退到的位置（玄参大人 2026-09-23 拍板）。
///
/// 不为 0 的原因：adult 阶段进度由自动成长每日回填（普通植物约 10%/天、精品约 5%/天），
/// 回落到该下限后需重新养满至 1.0 才能再盛开，从而制造一个可见的「休整期」
/// （普通植物约 (1-下限)/0.10 天，精品约 (1-下限)/0.05 天）。0.5 → 普通约 5 天 / 精品约 10 天。
const double kBloomWiltProgressFloor = 0.5;

// ───────────────────────────────────────────────────────────────────────────
// 花期养护「保花」口径（玄参 2026-10-12 拍板，F111）
//
// 背景：盛开植物此前**禁止浇水 / 施肥**（careQuota 只认 growing / wilting），
// 但枯萎状态机对 bloomed 一视同仁（≥ [kPlantWiltDays] 天不浇水同样枯萎）
// → 「开花植物显示口渴却不能浇」+「浇不了水就看着它枯」的死锁。
//
// 拍板口径：
//  ① **开花期可养护**：浇水 / 施肥放行（不加成长进度——进度已 1.0），意义 =
//     重置枯萎计时 + 保住**次日晨露奖励的满额**；
//  ② **不延长花期**（玄参明确：延长 = 多给奖励，花园是消耗阳光的场景，不加收入）；
//  ③ 忘养护**不归零**：次日晨露阳光按 [kBloomDewNeglectFactor] 折损、
//     并由 [kBloomDewMinSunlight] 保底（「度」= 变少而不是没有）。
// ───────────────────────────────────────────────────────────────────────────

/// 次日晨露「养护达标」判定：晨露 [dueAt] **前一天**该株的养护动作
/// （`plant_water` + `plant_fertilize` 账本条数之和）达到本条数即算达标。
const int kBloomDewCarePerDayRequired = 1;

/// 未达标的**阳光折损系数**（向上取整，且不低于 [kBloomDewMinSunlight]）。
///
/// 只折阳光、不折碎片 / 种子：碎片是稀有资源，折损过狠会破坏体感；
/// 且花园定位是**消耗阳光**，调阳光即调收支。
const double kBloomDewNeglectFactor = 0.5;

/// 折损后**保底阳光**（晨露永不为零 —— 玄参口径「不能说完忘就一点都没有」）。
const int kBloomDewMinSunlight = 1;

/// 一株花最多**挂几份**未领取的晨露（玄参 2026-11-01 拍板：上限 3 条，超出自动入账）。
///
/// 背景：晨露在开花瞬间就把**整个花期**的每个 08:00 预登记进库（见
/// `PlantGrowthService._enqueueBloomRewards`），到点即「可收集」。此前不设上限，
/// 孩子几天不来收，同一株头顶就会并排堆出一串晨露图标（F168 溢出问题的根源，
/// 当时只兜住了视觉溢出，数量仍会无限增长）。
///
/// 口径：每株**已到期未领取的每日晨露**最多保留 [kBloomDewPendingMax] 份供孩子点击，
/// **更晚到期的**由 `PlantGrowthService._autoSettleOverflowDews` 在 tick 时直接结算入账
/// ——奖励不丢，界面有天花板，「第 4 天起当天新晨露直接发到余额」。
///
/// 🔴 只约束**每日晨露**（`rewardKind` = normal / premium），**不含开花瞬间奖励**
/// （`kBloomRewardPhaseInstant`）：后者是开花那一下的即时奖励，不该占晨露的额度，
/// 否则会把晨露挤掉。
const int kBloomDewPendingMax = 3;

// ───────────────────────────────────────────────────────────────────────────
// 成株后循环玩法 Batch 1（玄参大人拍板）：复开花节奏 + 花期双阶段奖励 + 精品碎片。
//
// 单点收口（宪法总纪律 #2）：下列增量 / 概率 / 区间 / 阈值全部集中于此，
// 任何服务或页面不得出现第二个相同含义的字面量。普通/精品双档差异化：
//   · 档位判定依据 [PlantSpecies.isPremium]（精品 = rare + legendary，见 `plant_species.dart`）；
//   · 复开花节奏：普通 7/14 天，精品 ×1.5（≈10.4/21 天）；
//   · 花期：普通 [kBloomDurationDays]（3 天），精品 [kBloomDurationDaysPremium]（4.5 天）。
//
// 校验口径（花谢回落下限 [kBloomWiltProgressFloor] = 0.5）：
//   普通 不养护 = 0.5 / 0.036 ≈ 14 天；满养护 = 0.5 / (0.036 + 3×0.007 + 0.015) ≈ 7 天。
//   精品 不养护 = 0.5 / (0.036 ÷ 1.5) ≈ 21 天；满养护 = 0.5 / (0.048 ÷ 1.5) ≈ 10.4 天。
// ⚠️ 2026-11-02 调整的是**浇水与施肥之间**的分配比例，两者合计 (3×0.007 + 0.015) = 0.036
//   与调整前 (3×0.008 + 0.012) 严格相等 → **复开花周期一个字都没变**，只有单次收益变了。
// ───────────────────────────────────────────────────────────────────────────

/// 复开花期间**自动回填**速率（普通植物，进度/天）。独立于首长成的
/// [kPlantGrowthHoursPerStageDefault] 推导值（10%/天），使复开花节奏与物种解耦。
const double kRebloomAutoProgressPerDay = 0.036;

/// 复开花期间**每次浇水**进度增量（普通植物）。日 3 次 → 0.021/天。
///
/// 🔴 **2026-11-02 玄参拍板调整（比例修正）**：0.008 → **0.007**。
/// 起因：玄参在精品植物上看到「浇水 0.5% / 施肥 0.8%」，而浇水 5☀、施肥 10☀ ——
/// 施肥**贵一倍却只多 50% 收益**，性价比反而低 25%（浇水 0.160%/☀、施肥 0.120%/☀）。
/// 要求：**保持每天总进度不变**，只把两者的相对比例掰正。
///
/// 调后（普通）：浇水 0.7% × 3 + 施肥 1.5% × 1 = **3.6%/天（与调整前严格相等）**
/// 性价比：浇水 0.140%/☀、施肥 0.150%/☀ —— 基本对齐，施肥略优 7%
/// （施肥贵一倍、收益也刚好一倍多一点点，符合「贵的东西稍微更值」的直觉）。
/// 精品 ÷ [kRebloomPremiumCycleMultiplier] 自动跟随：0.467% / 1.0%。
const double kRebloomWaterProgressGain = 0.007;

/// 复开花期间**每次施肥**进度增量（普通植物）。日 1 次 → 0.015/天。
///
/// 同步上面的比例修正：0.012 → **0.015**。见 [kRebloomWaterProgressGain] 的推导。
const double kRebloomFertilizeProgressGain = 0.015;

/// 精品植物复开花周期倍率：上述所有复开花增量 **÷ 本值**（节奏 ×1.5）。
/// 自动 0.036÷1.5 = 0.024/天；养护合计 (0.024+0.012)÷1.5 = 0.024/天。
const double kRebloomPremiumCycleMultiplier = 1.5;

/// 花期时长（天）· 精品植物。普通植物沿用 [kBloomDurationDays]（3 天）。
const double kBloomDurationDaysPremium = 4.5;

/// 开花瞬间**保底**基础阳光（100% 必给）· 普通植物。
const int kBloomInstantSunlight = 6;

/// 开花瞬间**保底**基础阳光（100% 必给）· 精品植物。
const int kBloomInstantSunlightPremium = 10;

/// 开花瞬间惊喜 · 精品碎片概率 · 普通植物（掉 1 片）。
const double kBloomInstantFragmentRate = 0.15;

/// 开花瞬间惊喜 · 精品碎片概率 · 精品植物（60% 掉 2 片 / 40% 掉 1 片）。
/// 玄参 2026-09-25 修订（变更 C）：精品档概率两阶段对齐，碎片 20%。
const double kBloomInstantFragmentRatePremium = 0.20;

/// 开花瞬间惊喜 · 精品碎片「掉 2 片」的条件概率 · 精品植物（否则掉 1 片）。
const double kBloomInstantFragmentDoubleRatePremium = 0.60;

/// 开花瞬间惊喜 · 本档物种种子概率 · 普通植物（掉普通物种种子）。
const double kBloomInstantSeedRate = 0.05;

/// 开花瞬间惊喜 · 本档物种种子概率 · 精品植物（掉精品物种种子）。
/// 玄参 2026-09-25 修订（变更 C）：精品档概率两阶段对齐，种子 10%。
const double kBloomInstantSeedRatePremium = 0.10;

/// 开花瞬间惊喜 · 大额阳光概率 · 普通植物。
const double kBloomInstantBonusRate = 0.20;

/// 开花瞬间惊喜 · 大额阳光概率 · 精品植物。
const double kBloomInstantBonusRatePremium = 0.25;

/// 大额阳光区间 · 普通植物（含端点）。
const int kBloomBonusSunlightMin = 10;
const int kBloomBonusSunlightMax = 20;

/// 大额阳光区间 · 精品植物（含端点）。
const int kBloomBonusSunlightMinPremium = 15;
const int kBloomBonusSunlightMaxPremium = 25;

/// 第二段奖励（花开后掉落待收集）的延迟（小时）。
///
/// 玄参 2026-09-25 修订（变更 A）：由 24h 改为 **48h**；第二段奖励不再是 tick 自动发放，
/// 而是到期后在花盆旁掉落气泡，由小朋友**手动点击收集**（见 `PlantGrowthService.collectBloomReward`）。
///
/// ⚠️ **已废弃（2026-10-07 每日 8 点口径，玄参拍板）**：花开 48h 单条第二段已由
/// 「花期内每天 08:00 各掉一轮」取代（登记见 `PlantGrowthService._enqueueBloomRewards`）。
/// 本常量代码中已无调用点，仅作历史口径留存；字符串值 `bloom_reward_24h` 冻结不受影响。
const int kBloomRewardDelayHours = 48;

/// 第二段奖励 · 精品碎片概率 · 普通植物（掉 1 片）。
///
/// 玄参 2026-09-26 拍板（普通档两阶段统一）：第二段碎片率由 0.10 提到 **0.15**，
/// 与开花瞬间档一致（瞬间/第二段两阶段统一为「碎片 15% / 普通种子 5% / 大额 20% / 兜底 60%」）。
const double kBloomSecondPhaseFragmentRate = 0.15;

/// 第二段奖励 · 精品碎片概率 · 精品植物（50% 掉 2 片 / 50% 掉 1 片）。
/// 玄参 2026-09-25 修订（变更 C）：精品档概率两阶段对齐，碎片 20%（数值不变，仅口径对齐）。
const double kBloomSecondPhaseFragmentRatePremium = 0.20;

/// 第二段奖励 · 精品碎片「掉 2 片」的条件概率 · 精品植物（否则掉 1 片）。
const double kBloomSecondPhaseFragmentDoubleRatePremium = 0.50;

/// 第二段奖励 · 本档物种种子概率 · 普通植物。
const double kBloomSecondPhaseSeedRate = 0.05;

/// 第二段奖励 · 本档物种种子概率 · 精品植物。
/// 玄参 2026-09-25 修订（变更 C）：精品档概率两阶段对齐，种子 10%（原 12%）。
const double kBloomSecondPhaseSeedRatePremium = 0.10;

/// 第二段奖励 · 大额阳光概率 · 普通植物。
const double kBloomSecondPhaseBonusRate = 0.20;

/// 第二段奖励 · 大额阳光概率 · 精品植物。
const double kBloomSecondPhaseBonusRatePremium = 0.25;

/// 第二段奖励 · 基础阳光区间 · 普通植物（含端点）。
const int kBloomSecondPhaseBaseSunlightMin = 3;
const int kBloomSecondPhaseBaseSunlightMax = 6;

/// 第二段奖励 · 基础阳光区间 · 精品植物（含端点）。
const int kBloomSecondPhaseBaseSunlightMinPremium = 6;
const int kBloomSecondPhaseBaseSunlightMaxPremium = 10;

/// 初始免费物种 id（向日葵）：阳光价 / 碎片价均为 0，任何孩子首颗可白嫖。
///
/// 玄参 2026-09-27 物种表改版：定价派生里它是「免费」的唯一特例（普通档其余物种按
/// [kSpeciesFragmentCostCommon] 收碎片），故单点收口于此常量，供 `plant_seed.dart`
/// 与领域层 `PlantGrowthService.plantCost`、花园页前置校验共用，杜绝裸字面量。
const String kStarterSpeciesId = 'species_sunflower';

/// 物种种植价 · 碎片 · **普通档**（番茄 / 草莓）。
///
/// 玄参 2026-09-27 物种表改版：按物种计价，普通档物种在物种列表**直接兑换并种下**
/// 需消耗 10 片精品碎片（取代原「满 8 片手动解锁精品物种」旧体系）。
///
/// **F144（玄参 2026-10-22 拍板）**：6 → 10（普通）/ 10 → 20（精英）。价格只在
/// 种下时扣，已种植物与铲除返还（按阳光 300 / 500 计价）不受影响。
const int kSpeciesFragmentCostCommon = 10;

/// 物种种植价 · 阳光 · **普通档**（番茄 / 草莓，含向日葵第 2 株起）。
///
/// 玄参 2026-09-28 计价模型拍板：普通档物种**二选一** —— 阳光 或 6 碎片
/// （[kSpeciesFragmentCostCommon]）兑换种下。此常量对应「用阳光兑换」分支；
/// 精英档（[kSpeciesFragmentCostPremium]）仅碎片。
/// **C29 修订（玄参 2026-10-05 拍板）**：阳光价 400 → **300**；且植物**可重复种植**，
/// 向日葵不再是永久免费——**当前无存活向日葵时首株免费，第 2 株起同样按本价收阳光**。
const int kSpeciesSunlightCostCommon = 300;

/// 物种种植价 · 碎片 · **精英档**（星辰花 / 虹影蕨 / 珊瑚岭兰 / 翡翠绣球 / 月光兰）。
///
/// 玄参 2026-09-27 物种表改版 + 2026-09-28 计价模型：精英档（= `rare`，见
/// `PlantSpecies.isPremium`）物种兑换**仅碎片**，需消耗 20 片精品碎片。
/// 月光兰（精英）不再走阳光价（旧的 [kSpeciesMoonOrchidSunlightCost] 已废弃）。
///
/// **F144（玄参 2026-10-22 拍板）**：6 → 10（普通）/ 10 → 20（精英）。价格只在
/// 种下时扣，已种植物与铲除返还（按阳光 300 / 500 计价）不受影响。
const int kSpeciesFragmentCostPremium = 20;

// ── C29 铲除与一键操作（玄参 2026-10-05 拍板）──────────────────────────────

/// 铲除返还 · 计价基准 · **精英档**阳光等价价（**非购买通道**）。
///
/// 玄参 2026-10-05 拍板：精英植物仍**仅碎片兑换**（暂不开放 500 阳光购买），
/// 但铲除返还「统一按 50% 阳光返回，普通按 300 / 精英按 500 计算」——
/// 故精英的铲除返还基准单列为 500，勿与购买价混用（购买价只有碎片档）。
const int kSpeciesSunlightValuePremium = 500;

/// 铲除返还 · **普通档**（= [kSpeciesSunlightCostCommon] 300 × 50%）。
const int kShovelRefundCommon = 150;

/// 铲除返还 · **精英档**（= [kSpeciesSunlightValuePremium] 500 × 50%）。
const int kShovelRefundPremium = 250;

/// 账本 refType · 铲除植物返还（C29）。
///
/// ⚠️ 字符串值一经写入即冻结（append-only 对账源），改名只能改常量名不改值；
/// 已同步 `child_sunlight_history_page.dart` 的 `refLabelOf`（「铲除返还」）。
const String kPlantShovelRefundRefType = 'plant_shovel_refund';

/// 一键操作（悬浮按钮）出现门槛 · **已种植株数下限**（C29）。
///
/// 玄参 2026-10-05 口径：「花园植物大于 3 盆的时候弹出来」→ 存活株 ≥ 4 才显示；
/// 订阅门控后补（当前所有孩子可用）。
const int kOneClickMinPlants = 4;

/// 重复种子自动分解 · 植物碎片数 · **普通档**（玄参 2026-09-29 拍板）。
///
/// 口径：种子掉落**允许重复**（不再排除已持券物种）；结算（手动收集 / 花谢兜底）时若
/// 该物种已持免费种植券 → 种子**自动分解**为 [kDuplicateSeedDecomposeFragmentsCommon]
/// 片植物碎片入账（券不重复写）。派生文案见花园页 `_outcomeParts`，勿散落字面量。
const int kDuplicateSeedDecomposeFragmentsCommon = 3;

/// 重复种子自动分解 · 植物碎片数 · **精英档**（玄参 2026-09-29 拍板）。
///
/// 精英档（= `rare`，见 `PlantSpecies.isPremium`）重复种子自动分解为 5 片
/// （[kSpeciesFragmentCostPremium] 为种植价，勿混用）。
const int kDuplicateSeedDecomposeFragmentsPremium = 5;

/// 账本 refType · 开花瞬间奖励（保底 + 惊喜 roll）。
const String kBloomRewardRefType = 'bloom_reward';

/// 账本 refType · 第二段（花开后掉落）奖励。
///
/// ⚠️ 常量名已随 Batch1 修订统一为 `SecondPhase`；但**字符串值 `'bloom_reward_24h'` 冻结不改**——
/// 它已写入历史账本，改名会破坏对既有记录的按 refType 对账（此值仅作写入标记，当前无运行时查询依赖）。
const String kBloomSecondPhaseRefType = 'bloom_reward_24h';

/// 待发奖励的**阶段**标识（落 `pending_bloom_rewards.reward_kind`）· **开花瞬间**。
///
/// 玄参 2026-09-26 变更 B：开花瞬间奖励不再即时入账，改为写入一条 `due = bloomedAt`
/// 的待收集记录（即刻可收集气泡），点击后才入账；花谢前未点则兜底自动到账。
/// 第二段（花开 48h 后掉落）阶段沿用 [kBloomRewardKindNormal] / [kBloomRewardKindPremium]
/// （该两值同时兼作第二段的档位标识，与历史行一致）。
const String kBloomRewardPhaseInstant = 'instant';

/// 第二段待发奖励的档位标识（落 `pending_bloom_rewards.reward_kind`）· 普通。
const String kBloomRewardKindNormal = 'normal';

/// 第二段待发奖励的档位标识 · 精品。
const String kBloomRewardKindPremium = 'premium';

/// 「同轮花期」判定的**时钟容差**（秒）· F78 修订（玄参 2026-10-07）。
///
/// 背景：待收集奖励「可收集」的单点判据是「植物盛开 且 `dueAt >= bloomedAt`（属本轮花期）」。
/// 开花瞬间奖励登记时 `dueAt = bloomedAt`（同一 `now`），本应恒等；但极端情况下
/// （时钟回拨 / 存储精度 / 催熟与 tick 的 `DateTime.now()` 基准微差）可能出现
/// `dueAt` 比 `bloomedAt` 早若干毫秒的**同 tick 抖动** → 被误判为「旧轮」而不可收集
/// （玄参 2026-10-07 真机「催熟后看不到奖励」的兜底防线）。
///
/// 容差取 1s：足以吸收任意时钟抖动，又远小于「两次真实开花」的最短间隔
/// （复开花最快 ≈7 天；调试连点催熟也 ≳1s），故**不会**把旧轮 pending 重新算作可收集、
/// 不会回归 F78「头顶蹦出一排图标」。
const int kBloomSameRoundToleranceSeconds = 1;

// ───────────────────────────────────────────────────────────────────────────
// M3 任务模板配置常量（T05，§4.4 / §8.2）。禁止裸字面量。
// ───────────────────────────────────────────────────────────────────────────

/// 任务最少专注分钟默认值（§8.3 对齐 WFD 门槛 15）。
const int kTaskMinFocusDefault = 15;

/// 任务阳光奖励默认值（§4.4；用户 2026-09-21 拍板：非联动项默认 8 ☀）。
const int kTaskRewardDefault = 8;

/// 任务阳光奖励下限（§4.4 区间 5–15）。
const int kTaskRewardMin = 5;

/// 任务阳光奖励上限（§4.4；用户 2026-09-21 拍板：非联动项最大 15 ☀）。
const int kTaskRewardMax = 15;

/// 联动成长项奖励阳光比例上限：奖励 ≤ 最少专注分钟 × 40%（用户 2026-09-21 拍板）。
const double kTaskRewardRatio = 0.4;

// ───────────────────────────────────────────────────────────────────────────
// P0 · B 纪念册里程碑（§8.3 毕业纪念册）：类型标识 + 触发阈值单点收口。
// 玄参 2026-09-23 拍板采用以下 4 类；类型标识即 `milestone_event` 的 payload['type']，
// 阈值即「累计统计达到多少时视为新跨过该里程碑」。MemoirService 只引用本段常量，
// 禁止在服务或页面里写裸字面量（阈值与标识均在此单点收口）。
// ───────────────────────────────────────────────────────────────────────────

/// 里程碑 1「首个有效专注日」：类型标识。
const String kMilestoneFirstValidFocusDayType = 'first_valid_focus_day';

/// 里程碑 1 阈值：累计有效专注日数 ≥ 本值即达成（首个有效专注日 = 1）。
const int kMilestoneFirstValidFocusDayDays = 1;

/// 里程碑 2「累计专注满 600 分钟」：类型标识。
const String kMilestoneFocusTotal600MinType = 'focus_total_600min';

/// 里程碑 2 阈值：累计专注分钟数 ≥ 本值即达成（600 分钟 = 10 小时）。
const int kMilestoneFocusTotal600MinMinutes = 600;

/// 里程碑 3「累计有效专注日满 30 天」：类型标识。
const String kMilestoneValidDays30Type = 'valid_days_30';

/// 里程碑 3 阈值：累计有效专注日数 ≥ 本值即达成（30 天）。
const int kMilestoneValidDays30Days = 30;

/// 里程碑 4「首株植物开花」：类型标识。
const String kMilestoneFirstBloomType = 'first_bloom';

/// 里程碑 4 阈值：累计开花植物数 ≥ 本值即达成（首株开花 = 1）。
const int kMilestoneFirstBloomCount = 1;

// ───────────────────────────────────────────────────────────────────────────
// 序列帧动效与花园氛围音（玄参 2026-09-28 素材落地）。禁止裸字面量。
//
// 素材契约（`docs/美术资源_序列帧与音频命名规范_v1.md` + 交付实况）：
//   · 序列帧目录 `assets/fx/grow/{物种}/{过渡名}/frame001..N.webp`（三位零填充；
//     2026-10-13 起成长帧走 WebP q95 压缩管线 `tools/convert_grow_fx.py`）与
//     `assets/fx/care/{water|fertilize|weed|pest}/frame001..N.webp`（2026-11-25
//     装包瘦身批：PNG→WebP q95，`tools/convert_assets_webp.py`）；
//   · **每帧时长 = 音频时长 / 帧数**（玄参口径：「动画帧的播放速度与对应的音频时间
//     保持一致」）——下列时长常量来自对交付 mp3 的 ffprobe 实测（192kbps）；
//   · 花园氛围音 `assets/audio/bgm/background.mp3`（10s），花园 tab 每
//     [kGardenAmbientIntervalSeconds] 秒播一次、离开即停（玄参拍板）。
// ───────────────────────────────────────────────────────────────────────────

/// 序列帧文件名起始编号（三位零填充，`frame001` 起）。
const int kFxFirstFrameNumber = 1;

/// 序列帧文件名位数（`frame001` → 3 位零填充）。
const int kFxFrameDigits = 3;

/// 每组序列帧的帧数（本次交付五组均为 25 帧；后续组数不同时在此按组拆分）。
const int kFxFrameCount = 25;

/// 成长过渡帧 · 播放时长（毫秒）· 种子→幼苗（= 音频 4.10s，25 帧 ≈164ms/帧）。
const int kGrowSeedToSproutDurationMs = 4100;

/// 成长过渡帧 · 播放时长（毫秒）· 幼苗→成株（= 音频 4.10s）。
const int kGrowSproutToAdultDurationMs = 4100;

/// 成长过渡帧 · 播放时长（毫秒）· 成株→盛开（= 音频 4.10s）。
const int kGrowAdultToBloomedDurationMs = 4100;

/// 浇水效果帧 · 播放时长（毫秒）（= 音频 2.90s，25 帧 ≈116ms/帧）。
const int kCareWaterDurationMs = 2900;

/// 施肥效果帧 · 播放时长（毫秒）（= 音频 3.06s，25 帧 ≈122ms/帧）。
const int kCareFertilizeDurationMs = 3056;

// ── 除草 / 除虫效果帧（2026-10-03 玄参交付，27 帧 720×720）─────────────────
// 交互口径（玄参 2026-10-03）：点干扰物 → 播效果帧 + 音效（帧速 = 音频时长）→
// 播完干扰物渐变消失 → 花盆上方弹「XX成功，阳光+N」飘字（自下而上飘动淡出）。

/// 除草效果帧 · 帧数（`assets/fx/care/weed/` 27 帧；⚠️ 与 [kFxFrameCount] 25 不同组）。
const int kCareWeedFrameCount = 27;

/// 除虫效果帧 · 帧数（`assets/fx/care/pest/` 27 帧）。
const int kCarePestFrameCount = 27;

/// 除草效果帧 · 播放时长（毫秒）（= `care_weed.mp3` 4.10s，27 帧 ≈152ms/帧）。
const int kCareWeedDurationMs = 4101;

/// 除虫效果帧 · 播放时长（毫秒）（= `care_pest.mp3` 4.10s，27 帧 ≈152ms/帧）。
const int kCarePestDurationMs = 4101;

/// 除草效果帧 · 落点横向锚点（帧内比例；left = 盆心x − anchorX × 帧宽）。
///
/// 2026-10-03 玄参三轮微调：0.5 → 0.42 → **0.36**（逐轮「往右一点」= anchorX 减小）。
const double kCareWeedAnchorX = 0.36;

/// 除虫效果帧 · 落点横向锚点（口径同 [kCareWeedAnchorX]）。
///
/// 2026-10-03 玄参三轮微调：0.5 → 0.40 → **0.34**（药团/罐子逐轮右移，高度已定稿）。
const double kCarePestAnchorX = 0.34;

/// 除草效果帧 · 落点纵向锚点（帧内 y 比例，1.0 = 帧底贴盆口线）。
///
/// 2026-10-03 玄参两轮微调：1.0（铲子悬空）→ 0.56（落进盆土）→ **0.64**
/// （「往上一点」= anchorY 增大 = 帧上移）。
const double kCareWeedAnchorY = 0.64;

/// 除虫效果帧 · 落点纵向锚点（口径同 [kCareWeedAnchorY]）。
const double kCarePestAnchorY = 0.52;

/// 除虫效果帧 · 上下往复摆动幅度（逻辑像素，0 = 不摆）。
///
/// 玄参 2026-10-03：「喷在花盆土的位置，**或者上下来回喷一下**」——两条都做：
/// 帧整体下沉对准盆土，再叠加 ±[kCarePestBobPx] 的上下往复（两个来回），
/// 呈现「来回喷」的动感。除草是插入动作不摆。
const double kCarePestBobPx = 8;

/// 除虫效果帧 · 上下往复摆动次数（播放全程内的完整来回数）。
const double kCarePestBobCycles = 2;

/// 除草 / 除虫飘字 · 上飘总时长（毫秒）：弹出后自下而上飘动并淡出，走完自移除。
const int kClearHintRiseMs = 1600;

/// 除草 / 除虫飘字 · 上飘总距离（逻辑像素，向上为负）。
const double kClearHintRiseDistance = 36;

/// 提示卡（飘字 / 汇总提示）· 淡入时长（毫秒）· 所有提示共用（短促起手，不拖沓）。
const int kHintFadeInMs = 120;

/// 一键操作汇总提示 · **停留时长**（毫秒）· 玄参 2026-10-07 真机口径：
/// 「一键浇水的提示卡，还是在屏幕的最下面……淡出的时间还是很长」→ 改为**屏幕正中**
/// 确定性叠加 + 「显示约 1s 后快速淡出」。停留 [kOneClickHintHoldMs] + 淡出
/// [kOneClickHintFadeMs]，合计 ≈1.3s（比原 1s 单一控制器更快收尾）。
const int kOneClickHintHoldMs = 1000;

/// 一键操作汇总提示 · **淡出时长**（毫秒）· 停留结束后的干脆淡出（不再慢悠悠）。
const int kOneClickHintFadeMs = 300;

/// 播完效果帧后干扰物（杂草 / 蝗虫）**渐变消失**的时长（毫秒）：
/// 数据已写库，UI 先淡出该浮标再刷新草地（玄参口径「播放完杂草渐变消失」）。
const int kPestFadeOutMs = 300;

/// 成长过渡动画播完后的渐隐时长（毫秒）——玄参口径「播放完就可以直接渐变消失」。
const int kFxDisplayFadeOutMs = 300;

// ── 专注页向日葵序列帧（玄参 2026-09-29 素材落地）────────────────────────────
// 目录：`assets/fx/focus/sunflower/{idle|collect|settle|return}/frame001..N.webp`
//（三位零填充、从 001 起，播放顺序 = 文件名字典序）；目录常量见
// `frame_sequence_player.dart` 的 kFocus*FxDir。
// 每帧时长 = 音频时长 / 帧数（时长常量来自交付 mp3 的 afinfo 实测）。

/// 专注页 · 常态 idle 循环帧数（玄参 2026-09-30 替换 idle 为「向日葵看书」序列，由 46 增至 60 帧；5fps = 200ms/帧）。
const int kFocusIdleFrameCount = 60;

/// 专注页 · 1/3 进度收集阳光帧数（40 帧）。
const int kFocusCollectFrameCount = 40;

/// 专注页 · 结算庆祝帧数（36 帧）。
const int kFocusSettleFrameCount = 36;

/// 专注页 · 回来（欢迎）帧数（30 帧）。
const int kFocusReturnFrameCount = 30;

/// idle 循环单圈时长（毫秒）——玄参指定 5fps（200ms/帧），60 帧整圈 = 12000ms（12s），
/// 慢节奏不抢注意力。
const int kFocusIdleLoopDurationMs = 12000;

/// 收集阳光帧 · 播放时长（毫秒）= `focus_collect.mp3` 10.08s（40 帧 ≈252ms/帧）。
const int kFocusCollectDurationMs = 10083;

/// 结算庆祝帧 · 播放时长（毫秒）= `focus_settle.mp3` 6.09s（36 帧 ≈169ms/帧）。
const int kFocusSettleDurationMs = 6087;

/// 回来帧 · 播放时长（毫秒）= `welcome_back.mp3` 5.09s（30 帧 ≈170ms/帧）。
const int kFocusReturnDurationMs = 5094;

/// 自由专注 · 随光报信间隔（分钟）。
///
/// 自由模式（玄参 2026-09-30 拍板）：不预设时长、孩子自己决定何时结束、软件不做
/// 到时提醒；计时与产出照常，防沉迷底线（离席打断 / 日上限结算截断）不变。
/// 无计划时长的 1/3 进度无处安放，lvl2「收集阳光」改为**每满该间隔**触发一次。
const int kFreeFocusCollectIntervalMinutes = 15;

/// 专注页 · 收集阳光 / 欢迎回来 切换时的**交叉淡入淡出**时长（毫秒）。
///
/// 玄参 2026-09-30 反馈 idle↔collect/welcome 切换生硬突兀：舞台改为 idle 常驻底层、
/// 切换时在新相位之上叠层做交叉淡入（idle 渐隐、新相位渐显），播完再交叉淡出回 idle，
/// 使画面过渡平滑（不再硬切）。250ms 足够柔和不拖沓。
const int kFocusTransientCrossfadeMs = 250;

/// 专注页 · 「今日额度用完」轻提示卡驻留时长（秒）。
///
/// 玄参 2026-09-30 拍板：自由专注（无计划时长）下额度用完，不再新增额度看护
/// 定时器轮询——复用专注页既有秒级 tick 判定一次，命中后在**屏幕左上角**轻弹
/// 一张小卡（远离居中的向日葵，不遮挡），驻留本时长后自动淡出，**整场只弹一次**；
/// 超额的完整说明放在结算页（见 `settle_page.dart`）。
const int kFocusQuotaHintSeconds = 8;

/// 专注页向日葵舞台边长（逻辑像素）。
///
/// 玄参 2026-09-30 反馈「向日葵需要缩小显示」：横屏逻辑高约 360dp，原 320 几乎
/// 占满全高，收敛为 220（约占屏高 61%，时间区与底部提示各留出空间）。
const double kFocusStageSize = 220;

/// 欢迎回来最短离席门槛（秒）——玄参 2026-09-30 反馈「欢迎回来太灵敏，
/// 不在专注界面立刻触发」：离席 < 此值（默认 30s，如息屏几秒又亮）恢复在场时
/// 不弹「欢迎回来」、不播欢迎音，仅静默恢复（避免误触）。
const int kWelcomeBackMinAbsentSeconds = 30;

/// 成长过渡动画相对花盆格的放大倍数（居中放大演出，玄参拍板「居中放大演出」）。
const double kGrowFxScale = 1.4;

/// 花园氛围音资源路径（BGM 目录，玄参 2026-09-28 交付）。
const String kGardenAmbientAsset = 'assets/audio/bgm/background.mp3';

/// 花园氛围音播放间隔（秒）：进入花园立即播一次，之后每隔 N 秒再播一次。
const int kGardenAmbientIntervalSeconds = 30;

/// 许愿树页专属背景音（玄参 2026-11-22 交付；实测 10.083250 s / 242048 B /
/// md5 20fed91942ac72e7634d555c89c30cf8）。
///
/// 仅在 `/wish-tree` 页播放，离开即停（由 `AudioService.startWishTreeAmbient` /
/// `AudioService.stopWishTreeAmbient` 成对驱动，页面生命周期为唯一真源）。
const String kWishTreeAmbientAsset = 'assets/audio/bgm/wish_tree_ambient.mp3';

/// 许愿树背景音**起播周期**（秒）：每 N 秒播一次（C138 玄参反馈「循环与花园一致」）。
///
/// 与 [kGardenAmbientIntervalSeconds] 同口径 = 30：花园是 `Timer.periodic(N)` 触发；
/// 许愿树是「播完 → 等 N − 曲长占时 → 再播」的顺序协程，故两次起播间隔同样恒为 N。
/// 本曲 10.08s ⇒ 播完约静默 20s（不再是原先「播完再静默 30s」的 40s 周期）。
const int kWishTreeAmbientGapSeconds = 30;

/// 花园氛围音「启动尝试次数」（首次 + 重试）· F82（玄参 2026-10-07：
/// 「第一次安装后第一次进花园 BGM 不响，切几次 tab 才响」）。
///
/// 根因：冷启动首次使用播放器前会 `clearAssetCache()` 清 just_audio 资产拷贝缓存，
/// 随后**首次** `setAsset` / `play()` 可能因缓存目录被清 / 首次解码耗时**失败或静默未播**
/// ——此时 [_ambientShouldPlay] 仍为 true 但播放器实际未播，自愈监听有 1s 节流，
/// 于是要等下一轮定时器或切 tab 才补上。故首播**有限次重试**（3 = 首次 + 2 重试），
/// 仍失败则静默放弃（不卡 UI）。
const int kAmbientStartAttempts = 3;

/// 花园氛围音启动重试间隔（毫秒）· 首次失败后等待再重试（够首次解码就绪，又不拖沓）。
const int kAmbientRetryDelayMs = 400;

/// 氛围音 `setAsset`（加载/拷贝资源）的**超时上限**（毫秒）· F133。
///
/// 🔴 根因（玄参 2026-10-19 iPad 13 真机日志锁定）：just_audio 的 `setAsset` 返回的
/// Future **只在拿到 `ready` 时完成**；若加载途中被 `stop()` 打断，平台侧的等待会被
/// **丢弃**——既不完成也不抛错，**永远挂着**。而 [_ambientStarting] 重入闸门只在
/// `finally` 里复位 → 闸门**永久关死** → 该进程内氛围音再也不起播（只能杀 App）。
/// 正常加载实测 30~80ms（慢设备也就几百 ms），5s 已是极宽松上限。取 5s 而非更大值，
/// 是为了让「单次起播最坏耗时」（3 次尝试 × 5s + 2×400ms ≈ 15.8s）**稳稳小于**
/// [kAmbientStartGateStuckMs]，僵尸门兜底不会误伤正常重试。
const int kAmbientSetAssetTimeoutMs = 5000;

/// 氛围音「起播闸门」僵尸持有上限（毫秒）· F133。
///
/// 兜底 [kAmbientSetAssetTimeoutMs] 之外的**任何**平台卡死路径（不止 `setAsset`）：
/// 闸门被持有超过本值即视为僵尸，下一次 [playGardenAmbient] 强制复位并记 `zombie gate`
/// 日志。取 20s > 单次起播最坏耗时 15.8s，既兜住僵尸又绝不误伤正常重试。
const int kAmbientStartGateStuckMs = 20000;

/// SFX 播放期间花园氛围音被压低的音量（ducking）· 玄参 2026-10-07 真机：
/// 「种植/养护音效会打断花园背景音；需要优化，背景音正常播放，**或者**降低音量」。
///
/// 🔴 **2026-10-07 第 5 轮真机复测后由 0.35 改为 0.80**（原值 = -9.1 dB，过重）：
/// 设备日志（`/tmp/ambdiag.log`）实证 SFX 播放期间氛围音播放器**从未 pause/stop**，
/// 「戛然而止」的真因是**响度掩蔽**——素材实测 `background.mp3` 仅 -38.6 LUFS（峰值
/// -24.1 dB），而 `shovel.mp3` -14.8 LUFS（峰值 -0.3 dB），**峰值差 23.8 dB**：
/// 背景音本就轻到几乎听不见，任何更响的音效都会把它完全盖住。
/// 已用 EBU R128 把 BGM 统一到 -26 LUFS、全部 SFX 统一到 -20 LUFS（层级差 6 dB）。
/// 此时若再按 0.35 压低（-9.1 dB）等于把背景音重新按回「听不见」→ 仍会被听成打断；
/// 改 0.80（-1.9 dB）为**轻微让位**：SFX 清晰、背景音全程可闻、绝不出现「消失感」。
const double kSfxDuckAmbientVolume = 0.80;

/// 专注页 · **1/3（及后续每满间隔）进度「收集阳光」配音**（`focus_collect.mp3`
/// 10.08s）的音量（0~1）。
///
/// 🔴 **B13.24（玄参 2026-11-15）**：默认 1.0 → **0.5**（「提示音降低一些，
/// 降低到现在的一半，声音有点大」）。减半线性对齐（响度感知非严格减半，
/// 但项目既定音量口径都按线性 0~1 标量走，B13.7 击中 0.25 同款先例）。
const double kFocusCollectVolume = 0.5;

/// 专注到时 · 结束过渡 **5 秒倒计时配音**（`5s_countdown.mp3` 4.99s，进护眼卡
/// 前的缓冲）的音量（0~1）。
///
/// 🔴 **B13.24（玄参 2026-11-15）**：默认 1.0 → **0.5**（「护眼模式倒计时的声音
/// 也降低一半」）。与 [kFocusCollectVolume] 同批同幅度。
///
/// 🔴 **B13.26（玄参 2026-11-16：真机验收后再降一半）**：0.5 → **0.25**
/// （「5 秒倒计时的声音还是有点大」—— 在 B13.24 减半基础上再减一半）。
/// 线性减半，与同批 [kFocusCollectVolume] 的口径一致；[kFocusCollectVolume] 本轮**不动**。
const double kFocusEndCountdownVolume = 0.25;

/// ducking 恢复的兜底超时（毫秒）· 万一监听不到 SFX `completed`（加载失败 / 播放器异常），
/// 最多压低这么久即恢复，避免氛围音音量被永久钉死。
const int kSfxDuckMaxMs = 5000;

// ── 花园格几何（与 `garden_pot.dart` / `care_effect_overlay.dart` 共享）──────
// ⚠️ 只此一份：养护效果帧要按「盆口（根部）」精确定位，必须复用与花盆格完全相同的
// 布局参数。改这里 = 改花园格布局，务必同步跑 widget 测试与真机目检。

/// 美术图统一画布宽高比（高 / 宽 = 2000 / 1440，宪法 C13）。
///
/// 2026-10-09 由 2000/1200 加宽到 2000/1720（全局等盆宽 800 口径）；2026-10-11
/// 玄参拍板 B 档**收窄到 1440**：「不常用素材不能影响整个画面」——花盆显示占比
/// 800/1720=0.465 偏小，实测半跨排位 moon 855 > coral 793 > sunflower 盛开 784
/// （legacy 不可动）> jade 720 > 其余 ≤652，取画布 = 2×720 = 1440：盆占比升到
/// 800/1440 ≈ 0.556（+19.4%）。moon×3 / coral×3 六张超宽垂叶按成品逐图裁切
/// （`tools/trim_canvas_1440.py`，边缘 10px alpha 羽化），其余收框无损；
/// sunflower/shared/pot.png 维持 1200×2000 legacy（contain 按高度绑定缩放，
/// 盆显示恒 = 800/2000 × 高）。排版脚本 `tools/normalize_plant_art.py`。
const double kGardenArtAspect = 2000 / 1440;

/// 美术图宽占格宽比例。
///
/// 2026-10-09 由 0.86 上调到 0.92：画布加宽后盆显示占画布比例从 800/1200 降到
/// 800/1720，上调宽度比例部分找回盆的屏幕尺寸（0.92×800/1720 ≈ 0.428 格宽 vs
/// 旧 0.86×800/1200 ≈ 0.573 格宽）。
/// C48（玄参 2026-10-10）：上调到 **1.0**（满格宽）——用户反馈「花盆或者整体
/// 放大一些」；moon 垂叶贴画布缘，1.0 时相邻格叶尖仍有 ≈5px + 格间距 4px 空隙，
/// 不粘连。养护效果帧落点按同一常量计算，自动跟随。
const double kGardenArtWidthRatio = 1.0;

/// 花盆图下方「进度条 + 标签」区的固定高度（三类格子共用，保证同行盆底对齐）。
///
/// ⚠️ C65（2026-10-13）：本值是**手机（倍率 1.0）**下的高度。标签是文字，平板会被
/// 放大 1.3× → 底栏必须同步长高，否则胶囊撑破固定高（RenderFlex overflow）。
/// 故消费方一律走 `responsive.gardenPotFooterHeightOf(context)`，不要直接用本常量；
/// 本常量只作为「手机基准」被那个函数引用。
const double kGardenPotFooterHeight = 32;

/// 花盆标签胶囊内**文字行**的名义高度（C65 平板放大时底栏增量的基准）。
///
/// 依据：标签 `fontSize 11`（`garden_pot.dart`），默认行高系数 ≈1.17 → ≈13；
/// 向上取 **16** 留出余量与精英档描边，使「底栏 = 32 + 0.3×16 = 36.8」足以容纳
/// 1.3× 后的胶囊（实测需要 ≈32.7）。改标签字号必须复核本值。
const double kGardenPotLabelLineHeight = 16;

/// 格子横向内边距。
const double kGardenCellHorizontalPad = 2;

/// 格子纵向内边距（上下各 4）。
const double kGardenCellVerticalPad = 4;

/// **盆口（土面 / 植物根部）在植物画布高度上的比例**。
///
/// 实测依据：`assets/pots/pot.png`（1200×2000）内容 alpha bbox y = 1318~2000 →
/// 1318 / 2000 = 0.659。浇水 / 施肥效果必须落在这条线上（玄参口径「落在植物根部，
/// 而不是花盆底部」）。
const double kPotRimYFraction = 0.659;

/// 植物画布内**盆身宽度占比**（盆宽 800 / 画布 1440，C40「全局等盆」口径；
/// 2026-10-11 画布 1720→1440 收窄后从 0.465 升到 ≈0.556）。
///
/// 干扰物浮标（杂草 / 害虫）的尺寸与横向锚点一律**相对盆身**表达：
/// 2026-10-09 画布 1200→1720 加宽后盆在画布内占比从 0.667 降到 0.465，
/// 旧的画布比例锚点（left 0.17 / right 0.03）与定长尺寸（60px）全部错位——
/// 杂草跑到盆外左上角、且比盆还大（玄参 2026-10-11 真机反馈）。
const double kPlantPotWidthFraction = 800 / 1440;

/// 杂草浮标显示宽 = **盆显示宽 × 0.83**（2026-10-03 定稿 60px 时盆显示宽 72px
/// → 60/72 ≈ 0.83，玄参六轮调出来的「大而醒目」观感按比例保留）。
const double kWeedSizeToPotRatio = 0.83;

/// 害虫浮标显示宽 = **盆显示宽 × 0.72**（旧定稿 52px / 72px ≈ 0.72；
/// 高按素材横构图宽高比 30:52 跟随）。
const double kPestSizeToPotRatio = 0.72;

/// 杂草浮标**左缘 = 盆左缘**（旧 1200 画布定稿 left 0.17 ≈ 盆左缘 200/1200，
/// 视觉语义「长在盆口内、略偏左」；画布 1720 后改盆相对表达，值自动成立）。
const double kWeedLeftFraction = (1 - kPlantPotWidthFraction) / 2;

/// 害虫浮标**右缘距画布右缘比例**（视觉语义「趴在盆沿右沿、身体探出盆外
/// 164px（0.205 盆宽）」不变；2026-10-11 画布 1440 重算：
/// (720 − 400 − 164) / 1440 = 156/1440 ≈ 0.1083，旧 1720 画布为 0.172）。
const double kPestRightFraction = 156 / 1440;

// ── 养护效果帧落点锚点（实测 `assets/fx/care/*` 得出）──────────────────────
// 效果帧是 720×720 纯效果层：水壶 / 肥料袋在画布上方偏右，水柱 / 肥粒自左上往右下
// 流到画布**底边**（实测底部内容横向中心：water ≈ 0.21、fertilize ≈ 0.31）。
// 播放时把「落点」对齐盆口：帧底边 = 盆口 y，横向按锚点回推左边缘 →
// 水 / 肥恰好浇在植物根部，壶则自然位于植株上方偏右。

/// 浇水：水流末端在帧画布上的横向比例（相对帧宽）。
const double kCareWaterAnchorX = 0.21;

/// 施肥：肥粒末端在帧画布上的横向比例（相对帧宽）。
const double kCareFertilizeAnchorX = 0.31;

/// 效果落点在帧画布上的纵向比例（1.0 = 画布底边）。
const double kCareFxAnchorY = 1.0;

/// 效果帧显示宽度 = 格宽 × 本值（玄参口径：略大于格宽、允许越出格子边界）。
const double kCareFxWidthRatio = 1.15;

// ── 成长演出「中央焦点卡片」几何（玄参 2026-09-29 拍板）─────────────────────

/// 中央卡片宽度 = 屏幕短边 × 本值。
const double kGrowFxCardWidthRatio = 0.78;

/// 中央卡片圆角半径。
const double kGrowFxCardRadius = 24;

// ── 杂草 / 害虫（花园干扰物玩法，玄参 2026-09-30 拍板，口径 C26）────────────
// 每株**活的**植物每天各自 roll 一次：杂草 [kGardenWeedRate] / 害虫 [kGardenPestRate]
// 互相独立、**可同时出现**（同一天同一盆可以既有草又有虫）。
//  · 杂草 / 害虫只在其出现的**当天**有效：次日每日 roll 时自动清掉（不会永久卡成长）；
//  · **新种下的植株当天免疫**（C100-1）：`plant()` 直接写入「今日已 roll」，次日才参与
//    ——否则种下即被当场掷一次（55% 中招），孩子看到的是「刚种下就长草、当天不成长」；
//  · 存在期间该株**成长暂停**（当天不涨进度），点掉图标即恢复；
//  · 拔草 +[kGardenWeedReward] 阳光 / 除虫 +[kGardenPestReward] 阳光，走账本入账。

/// 杂草出现概率（每株每天独立 roll；口径 C26）。
const double kGardenWeedRate = 0.40;

/// 害虫出现概率（每株每天独立 roll，与 [kGardenWeedRate] 互不排斥 → 可同时出现）。
///
/// 🔴 **2026-10-19 由 0.25 调到 0.30**（C100-2，玄参拍板）：孩子反馈「养了好几天向日葵，
/// 种子阶段杂草经常见、从来没见过害虫」——25% 下连续 7 天一只不出的概率仍有 13%，
/// 加上蝗虫素材高度只有宽度的 0.577（趴在盆沿右侧），视觉上比杂草小得多，很容易被忽略。
/// 玄参明确**不放大素材、不加待机动画**，只把概率提到 30%（杂草保持 40%）。
const double kGardenPestRate = 0.30;

/// 拔草奖励阳光。
const double kGardenWeedReward = 1;

/// 除虫奖励阳光。
const double kGardenPestReward = 2;

/// 账本 `refType`：拔草。
/// ⚠️ 字符串值**一经写入即冻结**（append-only 对账源）：改名只能改常量名，
/// 不改本值，否则历史行与新行的 tag 分裂。新增 refType 必须同步
/// `child_sunlight_history_page.dart` 的 `refLabelOf`，否则孩子端显示「其他」。
const String kGardenWeedRefType = 'plant_weed';

/// 账本 `refType`：除虫（冻结约束同 [kGardenWeedRefType]）。
const String kGardenPestRefType = 'plant_pest';

/// 账本 `refType`：浇水（冻结约束同上 —— **字符串值一经写入即冻结**）。
///
/// ⚠️ 该值在 `PlantGrowthService.water()` 内历史上以**字面量** `'plant_water'`
/// 写入（每浇一次水正好一条扣费行），与本能值逐字节一致。此处补常量仅供
/// **只读统计方**（孩子端「我的 → 花园统计」）引用，不改既有写入点 ——
/// 改写入点会扩散到 6 处，收益为零、风险非零。
const String kPlantWaterRefType = 'plant_water';

/// 账本 `refType`：施肥（冻结约束与说明同 [kPlantWaterRefType]）。
const String kPlantFertilizeRefType = 'plant_fertilize';

/// 杂草 emoji（**回退**：`kGardenWeedAsset` 图片加载失败时显示）。
const String kGardenWeedEmoji = '🌿';

/// 害虫 emoji（**回退**：`kGardenPestAsset` 图片加载失败时显示）。
const String kGardenPestEmoji = '🦗';

/// 杂草美术图（2026-10-03 玄参提供；**长在花盆里面**——盆口土面上，裸图直贴无白底）。
/// 加载失败回退 [kGardenWeedEmoji]，`assets/garden/` 已按目录登记进包。
const String kGardenWeedAsset = 'assets/garden/weed.png';

/// 蝗虫美术图（2026-10-03 玄参提供；**趴在花盆上**——盆身位置，横构图）。
/// 加载失败回退 [kGardenPestEmoji]。
const String kGardenPestAsset = 'assets/garden/pest.png';

// ── 空花盆干扰物（F155-B，玄参 2026-10-27 拍板）──────────────────────────────
// 口径（不得自行更改）：
//  · **空花盆（没种植物）每天也独立 roll** 杂草 / 害虫 —— 不再只有「种了植物才长」；
//  · 清理奖励**与植物完全一致**：[weedRewardOf]（基础 [kGardenWeedReward] = 1 ☀）/
//    [pestRewardOf]（基础 [kGardenPestReward] = 2 ☀），含称号加成，走账本入账；
//  · 频率**比植物低一半**（植物 [kGardenWeedRate] 0.40 / [kGardenPestRate] 0.30
//    → 空盆 0.20 / 0.15）：空盆没有「成长暂停」的惩罚，只提供每日一点小互动；
//  · **不阻挡种植**：点空盆照常弹种植选择；种下后该盆的空盆干扰物立即消失
//    （不返还、不再显示）。
//
// 期望产出（经济侧核对用，非精确模型）：满 12 个空盆时 ≈ 12×0.20 = 2.4 草/日 +
// 12×0.15 = 1.8 虫/日 ≈ 2.4×1 + 1.8×2 ≈ **6 ☀/日** 上限量级 —— 与植物干扰物
// （12 株满园 ≈ 12×0.4 + 12×0.3×2 ≈ 12 ☀/日）同阶但更小，属可控范围。
//
// 🔴 与植物侧 `plants.weed_pest_roll_day` **共用同一套语义**（存「出现当天零点」，
// 非当天自动失效；`rollDay` = 幂等锚），但**落在独立的表** `empty_pot_disturbances`
// —— 空盆没有 plant 行可挂，且「种下即清」要求按盆（potIndex）定位。

/// 空花盆杂草出现概率（每个空盆每天独立 roll；= 植物 [kGardenWeedRate] 的一半）。
const double kEmptyPotWeedRate = 0.20;

/// 空花盆害虫出现概率（每个空盆每天独立 roll；= 植物 [kGardenPestRate] 的一半）。
const double kEmptyPotPestRate = 0.15;

// ───────────────────────────────────────────────────────────────────────────
// C28 少儿护眼休息（20-20-20 变体·特色功能，玄参 2026-10-03 初稿 / 2026-10-04 收口）
//
// 单点纪律（宪法总纪律 #2）：护眼的**节奏 / 时长 / 奖励 / 提示文案**全部收口在这里，
// 任何页面不得再出现第二个相同含义的字面量（尤其「63」「+2」「20 分钟」「10 分钟」
// 与那句「不可跳过」）。
//
// 三条口径锚点（口径裁定表 v1 C28，2026-10-05 素材定稿修订）：
//  · 场内「累计注视每满 N 分钟」＝一次护眼，护眼期间**计时暂停**、不计入专注时长、不产光；
//  · 场末「距上次护眼之后的本段注视 ≥ [kEyeCareSessionEndMinutes] 分钟」→ **结算页之前**
//    插一次护眼卡（先护眼、后领奖励，防孩子为拿奖励跳过护眼）；
//  · **单次护眼总时长固定，家长端不设、不可调**（玄参 2026-10-04 拍板砍掉设置项；
//    2026-10-09 C43 素材改版：5 段拼 1 段 640 帧 + 单配音 63.97s，见 [kEyeCareSegment]）。
// ───────────────────────────────────────────────────────────────────────────

/// 护眼提醒**总开关**默认值（家长端默认开）。
const bool kEyeCareEnabledDefault = true;

/// 护眼触发**间隔**（分钟）默认值：场内累计注视每满 20 分钟 → 一次护眼。
const int kEyeCareIntervalMinDefault = 20;

/// 护眼触发间隔**合法下限**（分钟）：家长端下拉档位不能低于此值。
const int kEyeCareIntervalMinMin = 5;

/// 护眼触发间隔**合法上限**（分钟）。
const int kEyeCareIntervalMinMax = 60;

/// 家长端「护眼触发间隔」可选档位（分钟，含默认值 20）。
const List<int> kEyeCareIntervalOptions = <int>[5, 10, 15, 20, 30];

/// 是否**允许孩子跳过**护眼卡默认值。
///
/// C48（玄参 2026-10-10 拍板）：默认**不允许**（关闭）——护眼是硬性休息，
/// 跳过口子默认不开，家长可显式打开。既有库由 v19→v20 迁移把历史默认 true
/// 统一翻为 false（口径变更，显式开启过的设置同样重置，见迁移注释）。
const bool kEyeCareSkipAllowedDefault = false;

/// 单次护眼**总时长**（秒）——固定值，**家长端不设、不可调**（玄参 2026-10-04 拍板；
/// 2026-10-05 素材定稿由 60 → **63**；2026-10-09 C43 新素材配音实长 63.974s，
/// 显示口径仍取 63，差 <1s 以播放收尾回调为准）。
///
/// 显示倒计时用；真实播放总长 = [kEyeCarePlaylist] 各段 `durationMs` 之和（≈63.97s，
/// 以音频实长为准，见 [kEyeCarePlaylistTotalMs]）。
const int kEyeCareDurationSeconds = 63;

/// 护眼卡**播放段**（单段）。
///
/// **C43（玄参 2026-10-09 交付定稿）**：5 段素材（close/doitagain/lookTip/look/done）
/// 已由玄参剪辑拼为 **1 个完整视频**再逐帧导出——段间过渡更丝滑，旧 5 套帧与
/// 5 段配音**全部弃用删除**。新契约：
///  · 帧：`assets/fx/eyecare640/frame001..640.webp`（720×720，640 帧），
///    **WebP q95 压缩**（284.4M PNG → 40.2M，-85.9%；PSNR≈44.8dB 视觉无损，
///    转换脚本 `tools/convert_eyecare640.py`，A/B 拼板 build/eyecare640_ab.png）；
///  · 配音：`assets/audio/sfx/eyecare.mp3`（63.974s @192kbps，afinfo 实测）；
///  · **帧速 = 帧数 ÷ 音频时长**（项目既有契约）：640 ÷ 63.974s ≈ 10.0fps。
/// ⚠️ 640 帧 × 2.07MB 解码位图 ≈ 1.3GB——**禁止整组预热**！[FrameSequencePlayer]
/// 对大帧组走**滑动窗口预热**（见 frame_sequence_player.dart），本段帧组远超阈值。
class EyeCareSegment {
  /// 帧目录（`assets/fx/` 下，禁止改动——与交付目录一一对应）。
  final String dir;

  /// 配音 mp3 asset 路径。
  final String sfxAsset;

  /// 本段帧数（已核：交付无缺号，见护栏测试）。
  final int frameCount;

  /// 本段播放时长（毫秒）= 配音实长（afinfo 实测，帧速 = 帧数 ÷ 时长）。
  final int durationMs;

  /// 屏幕阶段标题（配音已含口令，这里只做简短同步字幕）。
  final String label;

  /// 帧文件扩展名（默认 `png`；eyecare640 为 WebP 压缩管线产物 = `webp`）。
  final String frameExt;

  const EyeCareSegment({
    required this.dir,
    required this.sfxAsset,
    required this.frameCount,
    required this.durationMs,
    required this.label,
    this.frameExt = 'png',
  });
}

/// 护眼单段素材（C43，2026-10-09 玄参交付：5 段拼 1 段 + WebP q95）。
const EyeCareSegment kEyeCareSegment = EyeCareSegment(
  dir: 'assets/fx/eyecare640',
  sfxAsset: 'assets/audio/sfx/eyecare.mp3',
  frameCount: 640,
  durationMs: 63974,
  label: '跟着动画一起做，保护眼睛',
  frameExt: 'webp',
);

/// 护眼播放列表（C43 起恒为**单段**——保留列表结构以最小化调用方改动）。
const List<EyeCareSegment> kEyeCarePlaylist = <EyeCareSegment>[
  kEyeCareSegment,
];

/// 播放真实总时长（毫秒）= 配音实长（63.974s；显示口径取
/// [kEyeCareDurationSeconds] = 63s，两者差 <1s，以播放收尾回调为准）。
const int kEyeCarePlaylistTotalMs = 63974;

/// 护眼**英文**素材段（F152，2026-10-25 玄参交付接入）。
///
///  · 帧：`assets/fx/eyecare640_en/frame001..594.webp`（720×720，594 帧，
///    与 zh 同一 WebP q95 压缩管线 `tools/convert_eyecare640.py --src/--dst`）；
///  · 配音：`assets/audio/sfx/eyecare_en.mp3`（59.4547s @192kbps，afinfo 实测；
///    源 −17.58 LUFS → **+1.97dB 纯增益**对齐 zh 的 −15.88 LUFS，真峰 −1.73）；
///  · 帧速 = 594 ÷ 59.4547s ≈ 10.0fps（与 zh 契约同式）。
///  · 显示口径 `durationMs ~/ 1000` = 59s（zh 为 63s，[kEyeCareDurationSeconds]）。
/// ⚠️ 同样**禁止整组预热**（594 帧，[FrameSequencePlayer] 滑动窗口接管）。
const EyeCareSegment kEyeCareSegmentEn = EyeCareSegment(
  dir: 'assets/fx/eyecare640_en',
  sfxAsset: 'assets/audio/sfx/eyecare_en.mp3',
  frameCount: 594,
  durationMs: 59454,
  label: 'Follow along and protect your eyes',
  frameExt: 'webp',
);

/// 按**生效 locale 的语言码**选护眼段（F152）：en → 英文段，其余（zh / 其它）
/// 一律回退中文段（zh 是素材母版，i18n 回退口径与 [AppLocalizationsZh] 兜底一致）。
///
/// 语言码取自 [AppLocaleController.current]（与 L10nScope 同源同向），由页面在
/// initState 解析一次后整页共用——绝不在 build 里反复解析（防中途漂移撕裂）。
// ignore: avoid_classes_with_only_static_members
abstract final class EyeCareSegmentResolver {
  /// 生效语言码 → 素材段。
  static EyeCareSegment of(String languageCode) =>
      languageCode == 'en' ? kEyeCareSegmentEn : kEyeCareSegment;
}

/// 完整完成一次护眼的**奖励阳光**基础值。
///
/// 沿革：+2 → +3（玄参 2026-10-08）→ **+2（C78，2026-10-15）**：护眼 perk 前置到
/// Lv.1（[kPerkEyeCareBonus]），基础值全体降为 2 —— 未解锁 = **2☀**、Lv.1 起 =
/// **3☀**（与改版前已解锁水平持平）、**任何等级不再出现 4☀**。
const int kEyeCareRewardSunlight = 2;

/// 场末（结算页之前）插入护眼卡的**本段注视门槛**（分钟）：≥ 该值才打断，
/// 本段 < 该值不打断（交给「每 2 场休 10 分钟」大休息兜底）。
const int kEyeCareSessionEndMinutes = 10;

/// 场内护眼触发需要的**距计划结束最小剩余秒数**（C51 / 玄参 2026-10-10）。
///
/// 场长与触发间隔重合时（如 20 分钟场 + 20 分钟间隔），场内护眼恰好落在场尾：
/// 19:58 弹卡、护眼 63 秒做完回专注页、2 秒后就到时结算——节奏割裂且结算页
/// 「护眼奖励」行展示为 0（奖励统计此前只覆盖场末那次）。约束：剩余不足该值
/// **不再触发场内护眼**，留给场末流程（5s 预告 + 护眼 + 奖励随结算展示）接管。
const int kEyeCareInSessionMinRemainingSeconds = 60;

/// 账本 `refType`：护眼完成。
/// ⚠️ 字符串值**一经写入即冻结**（append-only 对账源）：改名只能改常量名，不改本值，
/// 否则历史行与新行的 tag 分裂。新增 refType 必须同步 `child_sunlight_history_page.dart`
/// 的 `refLabelOf`（现在指向 [kEyeCareRefLabel]「护眼」），否则孩子端显示「其他」。
const String kEyeCareRefType = 'eye_care_break';

/// 孩子端阳光来源里 `eye_care_break` 的显示文案（单点）。
const String kEyeCareRefLabel = '护眼';

/// 「不可跳过」提示文案（**单点收口，便于后期改词**）：家长关掉「允许跳过」时点跳过、
/// 以及护眼卡期间按系统返回键被拦截时，都弹这一句。
const String kEyeCareNotSkippableText = '不可跳过，请爱护眼睛';

/// 护眼卡主按钮文案（玄参 2026-10-08 定名：**跳过护眼休息**；C50 / 2026-10-10
/// 按钮合并后为**唯一出口**——原次按钮「跳过」与主按钮走同一套二次确认流，功能重复移除）。
///
/// 自然走完时系统自动收口进下一界面，主按钮的实际语义 = 提前结束 = 跳过：
/// 未走完手点它 → 二次确认（明示无奖励 + 爱护眼睛提示），确认后按跳过处理
/// （无奖励、不写账本）；家长禁跳时点击无效并弹「不可跳过」。
const String kEyeCareFinishLabel = '跳过护眼休息';

/// 未走完护眼流程就手点「完成休息」的二次确认**标题**（玄参 2026-10-08：视同跳过
/// 处理——需二次确认，确认后不发奖励；取消＝回护眼卡继续休息）。
const String kEyeCareEarlyFinishTitle = '还没休息完就结束吗？';

/// 未走完就手点「完成休息」的二次确认**正文**：明示「跳过后无奖励」+ 爱护眼睛提示。
const String kEyeCareEarlyFinishConfirmText =
    '护眼还没做完，现在结束就没有小阳光奖励哦。小眼睛要多休息才会亮晶晶，再坚持一下吧！';

/// 未走完确认卡的**继续休息**按钮文案（取消，回护眼卡）。
const String kEyeCareEarlyFinishStayLabel = '再休息一会儿';

/// 未走完确认卡的**确定结束**按钮文案（确认 → 按跳过处理：无奖励、不写账本）。
const String kEyeCareEarlyFinishQuitLabel = '确定结束';

// ───────────────────────────────────────────────────────────────────────────
// C61 响应式断点（平板适配基线，2026-10-13 玄参拍板）
//
// ⚠️ 判断题一律用 **shortestSide（屏短边）**，不用窗口宽度：本 App 全局锁竖屏
// （`main.dart` `setPreferredOrientations`），只有专注 / 护眼 / 结算三处临时横屏
// —— 若按窗口宽度判，手机横屏（≈780 宽）会被误判成平板。shortestSide 表达的是
// 「设备物理上多大」，对本 App 才是正确抽象。
//
// 档位对齐 Material 3 window size class（Compact <600 / Medium 600–839 /
// Expanded 840–1199 / Large 1200–1599），但本项目只**二分**：
//   · `shortestSide <  600` → **手机**：走原有路径，**零像素变化**
//   · `shortestSide >= 600` → **平板**：走「限宽 + 居中」路径
// 目标设备：荣耀平板 9（12.1″ 2560×1600，竖屏逻辑宽 ≈800dp = Medium；锁竖屏）。
//
// 派生值全部由 `lib/shared/responsive.dart` 的纯函数给出，页面**不得内联算式**
// （对齐本文件「防孪生」总纪律）。
// ───────────────────────────────────────────────────────────────────────────

/// 平板判定阈值：`shortestSide >= 600` 即平板（= M3 的 Compact/Medium 分界）。
const double kTabletShortestSideThreshold = 600;

/// 手机单侧紧凑缩放系数（R7-P0-03 / 玄参真机反馈「iPhone 图标按钮偏大」）。
///
/// 仅用于图2 顶部两枚入口（天气徽标 + 许愿树入口）与图3 许愿树底部三圆形按钮，
/// 手机 `shortestSide < 600` 乘 0.8，iPad 恒 1.0（逐字节不变）。
/// 系数单点可调（0.8~0.9），由 [compactScaleFor] 统一派生，页面不得内联。
const double kPhoneEntryScale = 0.8;

/// 成长演出卡**最大宽度**上限（先按 `kGrowFxCardWidthRatio` 算再钳制）。
///
/// 手机 390：390 × 0.78 ≈ 304 < 360 → 不受影响。
/// 平板 800：624 → **钳到 360**。否则卡内播放区（卡宽²）高达 596² 会糊满整屏。
const double kGrowFxCardMaxWidth = 360;

/// 花园花盆网格**自身净宽**上限（不含页面左右内边距 `pagePadH`）。
///
/// 手机 390：净宽 366 < 620 → 不受影响（**手机端零像素变化**）。
/// 平板 834（iPad Pro 11″ 竖屏）：810 → **钳到 620**，网格水平居中、两侧露出草地。
///
/// 取值意图（C64，2026-10-13 玄参 iPad 实测「盆栽偏小、下半草地空一大块」后拍板上调）：
///  · 格宽 = (620 − 6×2) / 3 ≈ **202.7**（手机 118 的 ≈1.72 倍，植物明显放大）；
///  · 行高 ≈ 368.6 → **6 个默认盆（2 行）≈ 741pt**，正好铺满平板草地有效区（≈750pt）；
///  · 原 480（格宽 156）在真机上只占上半段，下方空出一大片草地。
/// ⚠️ 代价：平板一屏只见 **2 行**（9 盆以上需在草地区域内滚动）。真机上原 480 受竖向
/// 可用高限制本来也只看得见 ≈2.3 行，故这次「3 行 → 2 行」的实际退化很小，换来盆栽放大 30%。
/// ⚠️ 该值由 `test/m3/garden_layout_v3_test.dart` 的「平板视口」组按 800×1280 视口实测锁定，
/// 调整前先看该测试（含「一屏可见行数」断言）。
const double kGardenGridMaxWidth = 620;

/// 底部导航栏**最大宽度**上限（平板下 5 个 destination 集中在中部，
/// 两侧用导航栏同色补满，保持「通栏底栏」视觉，避免被拉散）。
const double kNavBarMaxWidth = 600;

/// 底部导航栏 **label 基准字号**（= M3 `NavigationBar` 的默认 `labelMedium` 12sp）。
///
/// F142（玄参 2026-10-20 拍板，iPad 13″ 真机反馈「底部 5 个 tab 的文字太小」）：
/// 平板下实际字号 = `本值 × uiScaleOf(context)`（iPad 11″ ×1.3 → 15.6，
/// iPad 13″ ×1.6 → 19.2）；手机端**不参与本次放大**，走 M3 默认值（= 本值）。
///
/// ⚠️ 这是 C97「文字只走 textScaler」的**唯一豁免点**，见
/// `child_shell_page.dart` 的 `_navBar` 注释。
const double kNavBarLabelFontSize = 12;

/// 底部导航栏 **icon 基准尺寸**（= M3 `NavigationBar` 默认 24）。
///
/// F142：平板下实际尺寸 = `本值 × uiScaleOf(context)`；手机端不变。
const double kNavBarIconSize = 24;

/// 底部导航栏 **基准栏高**（= M3 `NavigationBar` 默认 80）。
///
/// F142：平板下实际栏高 = `本值 × uiScaleOf(context)`（iPad 11″ 104 / iPad 13″ 128）；
/// 手机端不变（仍是 80）。栏高必须与 label / icon **同乘同一个倍率**，否则
/// 放大的文字会被 80pt 的栏高裁掉。
const double kNavBarHeight = 80;

/// 平板 **基准 UI 放大倍率**（C65，2026-10-13 玄参 iPad 实测拍板；
/// **F129 起语义改为「锚点屏上的取值」，不再是所有平板的固定值**）。
///
/// ## 为什么需要
/// 平板逻辑宽 834 是手机 402 的 2.07 倍、逻辑高 1210 是 874 的 1.38 倍 —— 字号却仍是
/// 手机字号，于是「相对屏幕」看一切都偏小。玄参反馈：商店/成长卡片字偏小、花园里
/// 花盆下标签「看不清」、属性卡与玩法文案偏小、选种卡偏小，「整体文字都需要放大一些」。
///
/// ## 取值依据
/// 与上一轮「盆栽放大 480 → 620」（**1.29×**）同比例 → 取 **1.3**，文字与图形同比，
/// 不会出现「花盆变大了字还那么小」的错位。
///
/// ## F129（大尺寸平板上字号仍偏小）：本常量降级为**基准值**
/// 玄参 iPad Pro 13″（1032×1376）实测「字体和内容都很小」，而**同一份代码**在
/// iPad Pro 11″（834×1194）上正常。根因：原先平板倍率是**固定常量 1.3**，只按
/// `shortestSide >= 600` 二分，与设备实际尺寸无关 → 两台 iPad 拿到相同的**绝对**字号，
/// 13″ 物理屏更大，视觉上就偏小。玄参要求「任何尺寸的平板都自动按比例放大，不能换一台
/// 平板就重新配置一次」。
///
/// 现语义：本常量 = **锚点屏 [kTabletUiScaleBaseShortestSide] 上的倍率**；
/// 更大屏由 `responsive.tabletUiScaleFor(shortestSide)` 按短边比例上调（钳到
/// [kTabletTextScaleMax]）—— **只放不缩**，故 iPad 11″ 及更小的平板逐位零回归。
///
/// ## 消费路径（**两条都必须走 `responsive.dart` 的派生函数**，防孪生）
///  ① **文字** → `responsive.tabletTextScaler(device, shortestSide:)` 注入
///     `MediaQuery.textScaler`（全局生效，见 `app.dart` 的 `MaterialApp.router(builder:)`）；
///  ② **素材图形**（图片/徽标等文字之外的定尺寸元素）→ `responsive.uiScaleOf(context)`
///     乘在各自的 width/height 上（文字会自动缩放，图片不会）。
///
/// ⚠️ 手机端：倍率恒 = 1.0（`uiScaleOf` / `tabletTextScaler` 都带平板闸门）→
/// 「手机零像素回归」红线不破。
/// ⚠️ 依赖固定高度的容器必须跟着放大，否则文字撑破：已处理的点见
/// `kGardenPotFooterHeight`（花盆标签胶囊底栏）与 `BloomRewardIcon`（产物徽标）。
const double kTabletUiScale = 1.3;

/// 平板 UI 放大倍率的**锚点屏短边**：iPad Pro 11″ 竖屏 = 834pt（F129）。
///
/// 该尺寸下放大倍率恰为 [kTabletUiScale]（1.3，**iPad 11″ 零回归**）；
/// 更大屏按 `shortestSide / 本值` 等比上调，上限 [kTabletTextScaleMax]。
///
/// 为什么锚 iPad 11″ 而不是「荣耀平板 9 的 800」：玄参实机验证「11″ 上 1.3 倍正常」，
/// 把 1.3 钉在**已被确认正确**的那块屏上，其余尺寸向它对齐才不会有回归风险
/// （800 视口靠「只放不缩」的 `max(1.3, …)` 兜底，仍得 1.3）。
const double kTabletUiScaleBaseShortestSide = 834;

/// 平板放大倍率**上限**（F129 起同时是「文字总倍率上限」）。
///
/// 双重含义，两处都钳到本值：
///  · 尺寸放大：`tabletUiScaleFor()` 随短边线性上调后截到这里 → iPad 13″（1032）
///    算得 1.609 被截成 **1.6**（+23% 相对 1.3，玄参可感知但不撑破布局）；
///  · 文字总倍率：设备自带缩放（iOS 超大字体 ≈1.35×）× 倍率后截到这里，
///    否则 1.35 × 1.3 = 1.755 会把既有布局撑破。
const double kTabletTextScaleMax = 1.6;

/// 平板**内容整体下移量**（逻辑点 pt，F142，玄参 2026-10-20 拍板）。
///
/// ## 来源与口径
/// 玄参 iPad Pro 13″ 真机反馈：「今日」页的背景图、中间内容卡片、漂浮的阳光胶囊
/// **都比手机偏上**，要求平板整体下移。三轮拍板：
///  · 第一轮（晚 18 时）：40pt —— 落地后玄参实测「感知不到变化」（40/1194 ≈ 3.3% 屏高）；
///  · 第二轮（晚 20 时，玄参看新包后拍板「再加大下移」）：**总量 100pt**（40 基础上再 +60）；
///  · 第三轮（晚 21 时，玄参提问「为什么 11″ 和 13″ 观感不一样」）：改为**随屏宽
///    线性放大**（本值成为 iPad 11″ 基准档，见 [kTabletDownshiftReferenceWidth]）；
///  · 单位 = **逻辑点**（不是屏高百分比）；
///  · 基准档下 iPad 11″ 与 iPad 13″ 同量（100pt），放大后 13″ ≈ 123.7pt。
///
/// ## 生效范围（**手机恒不生效**）
/// 只有 `isTabletOf(context) == true`（`shortestSide >= kTabletShortestSideThreshold`）
/// 时，消费方才加这个偏移量；手机端一律加 0（下面这些页面在手机上因此**逐像素零回归**）：
///  · `child_today_page.dart`：场景留白 `sceneGap` / 阳光气泡 `top` / 专注等级徽章 `top`
///    三处 +100，且底图锚点比例同步 `+ 100 / 屏高`（等效把底图也下移 100pt）；
///  · `child_task_page.dart`：「成长」页列表起点 `sceneGap` +100，底图锚点同比换算
///    —— 与今日页**同量下移**，保证切 tab 时两页背景分界线不跳动（玄参要求）。
///
/// ## 与 C67 冻结常量的关系（**不许改它们**）
/// [kTodayCardTopRatio]（0.40）/ [kTodayBgPanelTargetRatio]（0.37）/
/// [kGrowthListTopRatio]（0.34）是**手机与平板共同基线**，被
/// `test/m3/tab_bg_alignment_test.dart` 与 `test/qa/focus_level_guard_test.dart`
/// 逐值冻结。本常量是**叠加在基线之上的平板增量**，绝不替代/修改基线
/// —— 改基线必破手机零回归，故一律「基线 + 平板增量」两段式表达。
///
/// ⚠️ 为什么底图要跟着动而不是只动卡片：玄参抱怨的是「**背景图也偏上**」，
/// 与 C67 那轮「只动卡片、不动底图」的结论不同 —— 故平板下底图锚点比例也要
/// `+ kTabletContentDownshift / 屏高`（手机仍原样传 0.37 / 0.34）。
///
/// ⚠️ max 陷阱（C106-3）在任意增量下都成立：`sceneGap = max(基线×H + 本值, 分界线 + 3%H)`
/// 中两支都线性含本值，故恒取「基线比例」那一支的形态，不会出现 +2×本值。
///
/// ⚠️ **本值是 iPad 11″（834 宽）档位的基准量**，实际下移量要按屏宽线性放大
/// （见 [kTabletDownshiftReferenceWidth] 与 `responsive.tabletContentDownshiftOf`）
/// —— 底图 cover 缩放 ∝ 屏宽，同量下移在大屏会被「图放得更大」稀释（三轮实证）。
const double kTabletContentDownshift = 100.0;

/// [kTabletContentDownshift] 的**屏宽基准**（F142 三轮，玄参 2026-10-20 实证）。
///
/// 实际下移量 = `kTabletContentDownshift × 屏宽 / 本值`（`responsive.tabletContentDownshiftOf`）：
///  · iPad 11″（834）= 100（基准档，玄参已认可，逐位不变）；
///  · iPad 13″（1032）= 100 × 1032/834 ≈ **123.7**。
///
/// ## 为什么必须随屏宽放大（几何推导，玄参 21:39 提问「为什么 11 和 13 观感不一样」）
/// 底图是 **cover 铺满宽度**，缩放倍数 = max(屏宽/图宽, 屏高/图高)，平板上恒为
/// 宽主导 → **scale ∝ 屏宽**（成长图 1408×3104：iPad 11″ = 0.592 / iPad 13″ = 0.733）。
/// 向日葵头顶的屏幕位置 = 分界线 − (头顶→分界线的图内距离) × scale —— 分界线含
/// 下移量（线性项），但「头顶→分界线距离」随 scale 放大：13″ 的 scale 比 11″ 大
/// 23.7%，把 +100 的下移稀释掉 ≈78pt，**净效果 13″ 的头顶反而比 11″ 高 ≈16pt**
/// （「成长」胶囊与头顶贴得更近，玄参截图实证）。故下移量必须与 scale 同比例
/// 放大才能在两代平板上拉平孔隙；scale ∝ 屏宽 → 用屏宽做比例因子最简洁。
const double kTabletDownshiftReferenceWidth = 834.0;

// ───────────────────────────────────────────────────────────────────────────
// 孩子端 tab「时间边界」兜底刷新（C68，玄参 2026-10-14 反馈后拍板）
//
// 背景：孩子端 5 个 tab 由外壳 `IndexedStack` **保活**，原先只有「首次挂载 /
// 经济修订号变化 / 页面内动作」三类刷新触发，缺「切回本 tab」「App 回前台」
// 「停在页面上跨过 08:00 或跨天」——玄参实测：早上进花园，08:00 的晨露已在库里
// 到期却看不到头顶气泡，直到随手点开花盆再关掉（页面内动作触发刷新）才看到。
// 修法见 `lib/presentation/child/state/child_tab_refresh.dart` 的
// `ChildTabAutoRefresh`（方案 A：切回可见 / 回前台即刷；方案 B：可见期间低频兜底）。
// ───────────────────────────────────────────────────────────────────────────

/// 孩子端 tab 可见期间的**时间边界检查间隔**（秒）——方案 B 的轮询周期。
///
/// 取 **60s**（玄参口径「每 1~5 分钟」的下沿）：
///  · 08:00 晨露最多延迟 60s 出现在头顶气泡（孩子无法察觉的尺度）；
///  · 空转成本极低 —— 每次只做一次 `DateTime` 比较（[shouldRefreshForTimeBoundary]），
///    **不跨边界绝不查库**；
///  · 只在**当前可见**的 tab 上运行（不可见的 tab 一个定时器都不留）。
const int kChildTabBoundaryCheckSeconds = 60;

// ───────────────────────────────────────────────────────────────────────────
// C74 · 专注等级 → 专注称号（2026-10-14 玄参拍板；§10 修订为 40 级 + 9 称号）
//
// 口径（宪法级，见 `docs/口径裁定表_v1.md` C74）：
//  ① 驱动量 = **累计有效专注分钟**，从 App 首用累计（老用户跳级，允许跨多级）；
//  ② **40 级**门槛见 [kFocusLevelThresholdMinutes]；
//  ③ **9 个称号**（每 5 级一个）见 [kFocusLevelTitleLevels]（文案见
//     `core/i18n/title_l10n.dart`）；
//  ④ **经济层删除（C78，2026-10-15 玄参拍板）**：9 个称号节点升级**只解锁专属
//     属性、零阳光、零账本行**（废止原「阳光只在 9 个称号节点发、合计 102☀」）；
//     升级演出照播；🔴 历史已发阳光**不追回**——账本 append-only，只停发、
//     不清理、不写负向对冲行；
//  ⑤ **不做付费门控**；⑥ **只在孩子端今日页展示**；
//  ⑦ 玩法数值影响 = 仅 C77 称号专属属性（C74 原「不影响任何玩法数值」已修订）。
//  ⑧ **老用户首用静默跳级**：认等级与称号（§9；C78 后无阳光可补发，口径不变）。
//
// 🔴 三条总纪律：
//   · 阶梯**只以本文件的一种形态存在**（防孪生宪法总纪律 #2）：页面 / 结算 / 表格里
//     **不得**出现「2 小时 / 6 小时」等第二份写法（展示一律由小时→分钟换算派生）；
//   · `'focus_level_up'` 字符串值**冻结（append-only）**：改名只能改常量名，绝不改值
//     （一旦落库的历史行永不改）；
//   · 🔧 **满级节奏调整只需改 [kFocusLevelThresholdMinutes]**（C74 §2 附注：等比压缩
//     整表使满级 = 120h 也不动结构）。
//
// ⚠️ `kLevelUpAudioCue`（= `AudioCue.collectReward`）属 `lib/platform/audio_service.dart`，
// prd_params 不可 import 平台层，故就近定义在
// `presentation/child/widgets/level_up_fx_overlay.dart` 顶部（**音效替换点**）。
// ───────────────────────────────────────────────────────────────────────────

/// 最高等级（= [kFocusLevelThresholdMinutes].length = **40**）。
const int kFocusLevelMaxLevel = 40;

/// 各级门槛（**累计有效专注分钟**，唯一真源；UI 按「n 小时 m 分钟」展示）。
///
/// 索引 0 = Lv.1；🔴 **Lv.1 门槛 = 60 分钟**（不是 0 —— 累计不足 1 小时的孩子
/// `level = 0`「尚未解锁」，这是本功能唯一需要处理 `level == 0` 的地方）。
///
/// 判定：`累计分钟 >= 门槛` 即达到该等级（闭区间下界），取满足条件的最大等级；
/// 允许跳级（老用户一上线直接拿到应得等级）。
///
/// 小时 → 分钟换算（C74 §2 阶梯表，逐条核对）：
/// 1h/2h/4h/6h/8h · 11h/15h/19h/23h/28h · 33h/38h/44h/51h/57h ·
/// 65h/72h/80h/89h/98h · 107h/117h/127h/138h/149h · 160h/172h/184h/197h/210h ·
/// 224h/238h/252h/267h/282h · 298h/314h/331h/348h/365h。
const List<int> kFocusLevelThresholdMinutes = <int>[
  60, // Lv.1   1h
  120, // Lv.2  2h
  240, // Lv.3  4h
  360, // Lv.4  6h
  480, // Lv.5  8h
  660, // Lv.6  11h
  900, // Lv.7  15h
  1140, // Lv.8 19h
  1380, // Lv.9 23h
  1680, // Lv.10 28h
  1980, // Lv.11 33h
  2280, // Lv.12 38h
  2640, // Lv.13 44h
  3060, // Lv.14 51h
  3420, // Lv.15 57h
  3900, // Lv.16 65h
  4320, // Lv.17 72h
  4800, // Lv.18 80h
  5340, // Lv.19 89h
  5880, // Lv.20 98h
  6420, // Lv.21 107h
  7020, // Lv.22 117h
  7620, // Lv.23 127h
  8280, // Lv.24 138h
  8940, // Lv.25 149h
  9600, // Lv.26 160h
  10320, // Lv.27 172h
  11040, // Lv.28 184h
  11820, // Lv.29 197h
  12600, // Lv.30 210h
  13440, // Lv.31 224h
  14280, // Lv.32 238h
  15120, // Lv.33 252h
  16020, // Lv.34 267h
  16920, // Lv.35 282h
  17880, // Lv.36 298h
  18840, // Lv.37 314h
  19860, // Lv.38 331h
  20880, // Lv.39 348h
  21900, // Lv.40 365h（满级）
];

/// **称号解锁节点**（每 5 级一个，共 9 个；与 ARB 的 9 条 `shared_title_lv*` 一一对应）。
///
/// 🔴 F144（i18n 补齐）：称号**文案**已迁出本文件 → `core/i18n/title_l10n.dart`
/// 的 [focusLevelTitleL10n] / [focusLevelTitleRowL10n]（ARB key
/// `shared_title_lv1` … `shared_title_lv40`）。本文件只留**纯语义**的节点等级表。
const List<int> kFocusLevelTitleLevels = <int>[1, 5, 10, 15, 20, 25, 30, 35, 40];

/// 阳光账本 refType（🔴 **值冻结，append-only**）。
///
/// ⚠️ C78 经济层删除后称号节点**不再新增**账本行；历史行原样保留（不清理、
/// 不写负向对冲行），孩子端 `refLabelOf` 仍凭本值把历史行对账为「专注升级」。
const String kFocusLevelUpRefType = 'focus_level_up';

/// 阳光账本 refId 前缀：`refId = 'lv{n}'`（小写、无空格，防大小写分裂）。
///
/// 唯一生成入口是 `levelRefIdOf()`（`lib/domain/services/focus_level_service.dart`），
/// 页面**禁止拼字符串**。
const String kFocusLevelRefIdPrefix = 'lv';

// ── 升级演出序列帧素材（2026-10-14 玄参交付，C74 §6 修订二「每次升级都播」）─────

/// 普通升级（非称号节点）：36 帧 + `default_level_up.mp3`。
///
/// ⚠️ 目录名按玄参交付**原样使用**（`defaultLevelUp`，首字母大写驼峰）。
const String kLevelUpDefaultFxDir = 'assets/fx/levelUp/defaultLevelUp';

/// 称号节点（1/5/10/…/40）：41 帧 + `5_level_up.mp3`。
///
/// ⚠️ **目录名拼写就是 `5leveUp`（少一个 `l`）** —— 玄参交付时即如此，按现状使用、
/// **不重命名**（改名要同步 pubspec / 常量 / 素材目录三处，风险大于收益）。
/// 帧数不写死：运行期由 `resolveFxFrames` 读 AssetManifest 实测，这里只是兜底契约值。
const String kLevelUpTitleFxDir = 'assets/fx/levelUp/5leveUp';

/// 升级演出帧扩展名。
///
/// 2026-11-25 装包瘦身批：两套升级演出 35.15 MB PNG → 10.24 MB WebP q95
/// （−71%，画布 720² 与 alpha 通道零变化，`tools/convert_assets_webp.py`）。
const String kLevelUpFxFrameExt = 'webp';

/// 普通升级帧数（**兜底契约值**，运行期以 AssetManifest 实测为准）。
const int kLevelUpDefaultFrameCount = 36;

/// 称号节点帧数（**兜底契约值**，运行期以 AssetManifest 实测为准）。
const int kLevelUpTitleFrameCount = 41;

/// 普通升级演出时长 = `default_level_up.mp3` **实测** 3.5788s（afinfo）。
///
/// 帧速 = 帧数 ÷ 音频时长 = 36 ÷ 3.579 ≈ **10.06 fps**（C28「帧速 = 音频时长推导」先例）。
const int kLevelUpDefaultFxDurationMs = 3579;

/// 称号节点演出时长 = `5_level_up.mp3` **实测** 4.1796s（afinfo）。
///
/// 帧速 = 41 ÷ 4.180 ≈ **9.81 fps**。
const int kLevelUpTitleFxDurationMs = 4180;

/// 升级演出卡停留时长（毫秒）—— **未接素材时的兜底**（见 [kLevelUpFxHoldMsOf]）。
///
/// ⚠️ 仅作为「未命中素材序列帧」时的兜底停留时长；命中素材时实际停留由
/// [kLevelUpFxHoldMsOf] / LevelUpFxSpec.durationMs 决定（= 音频时长）。
///
/// 包络 = 弹入 `kGrowFxEnterMs`(360) → 停留 → 淡出 `kFxDisplayFadeOutMs`(300)。
/// 接入序列帧后停留时长取「该套素材的播放时长」，由 [kLevelUpFxHoldMsOf] 给出。
const int kLevelUpFxHoldMs = 1600;

/// 某类升级演出的停留时长（= 对应序列帧播放时长，音画同步）。
int kLevelUpFxHoldMsOf(bool isTitleNode) =>
    isTitleNode ? kLevelUpTitleFxDurationMs : kLevelUpDefaultFxDurationMs;

// ── 今日页等级徽章（方案 A：场景区左上，与右下阳光气泡同级）─────────────────

/// 徽章锚点 · `left = 屏宽 × 本值`（手机 402 → ≈16pt；平板 834 → ≈33pt）。
const double kTodayBadgeLeftRatio = 0.04;

/// 徽章锚点 · `top = 屏高 × 本值`（**手机**；402×874 → ≈96pt）。
///
/// ## 沿革
///  · 0.10 → 0.17（2026-10-14 上午）：躲「今日」标题带；
///  · 0.17 → **0.11**（2026-10-14 下午）：玄参真机反馈「徽章压住向日葵花头」。
///    依据（PIL 逐像素标定 `today.webp`）：向日葵立绘花瓣顶在源图 y≈583
///    （见 `kTodayBgSunflowerNormalizedRect`），手机 cover 几何下花头顶落在
///    屏 y≈157（390×844）/≈162（402×874）；0.17×844=143.5 的徽章（含独立提示行
///    总高 ~82pt）一路压到 ≈225pt，整盖花脸。
///
/// ## 为什么是 0.11 而不是 0.12（RenderBox 实测后微调）
/// 气泡改**包内容自适应高**后实测总高 ≈54pt。0.12 时最紧的机型（390×844）
/// 徽章底距花头顶只剩 ≈1.8pt，小屏 Android（360×800，长宽比恰 = 底图 0.45）
/// 更是**负余量**；0.11 时全部手机机型余量 ≥3pt（360×800 ≈3 / 390×844 ≈10 /
/// 402×874 ≈12），同时仍稳在「今日」标题 pill（底 ≈62~90pt）之下。
/// 度量护栏：`today_badge_bounds_test.dart`（徽章 ↔ 立绘 / 「今日」pill 两个
/// RenderBox 不相交 + 提示行收进气泡内）。
///
/// ⚠️ **平板不用本值的 top 部分**：平板徽章 top 不走固定比例（见
/// [kTodayBadgeHeadGap] 与 `child_today_page` 平板分支——F142 四轮起平板锚
/// 「花头立绘顶 − 间隙」再上移自身高度，等比复刻手机的相对关系）；
/// left 两端共用 [kTodayBadgeLeftRatio]。
const double kTodayBadgeTopRatio = 0.11;

/// 徽章锚点 · 平板 `top = 花头立绘顶（屏上）− 本值`，再整体上移徽章自身高度
/// （`FractionalTranslation(0,-1)`）= **贴在花头上方**（F142 四轮，
/// 玄参 2026-10-20 拍板「把 iPad 的称号胶囊按 iPhone 的布局放到左上角」）。
///
/// ## 为什么不沿用手机 0.11H + 下移量
/// cover 放大把手机「0.11H 徽章 vs 花头 0.18 图内顶」的相对关系拉散：
/// iPad 834×1194 上 0.11×1194+100 ≈ 231 会压进花脸（屏上 ≈140~505）。
/// 故平板挂到分界线实测值反算的花头几何上（`bgScreenYFromPanelLine`），
/// 下移/切 tab 自动同步；8pt 间隙 ≈ 手机上徽章底距花头顶的实测余量。
const double kTodayBadgeHeadGap = 8.0;

/// ⚠️ **已废弃（F142 四轮，2026-10-20）· 零消费点，仅存档**。
///
/// v4（2026-10-15）拍板「徽章移今日 pill 右下方红框」的平板 top 锚点（0.17→0.10），
/// 当时的根因「花头被 cover 抬到屏 y≈44、左上墙区被占」已被 F142 平板整体下移
/// 缓解（花头顶回落到 ≈140）。四轮玄参要求放回左上角 → 平板改走
/// [kTodayBadgeHeadGap] 几何锚定。新代码禁止引用。
// ignore: unused_element
const double kTodayBadgeTopRatioTablet = 0.10;

/// ⚠️ **已废弃（F142 四轮，2026-10-20）· 零消费点，仅存档**。
///
/// v4 平板右侧内边距（`right = 100pt`，与 [kTodayBadgeTopRatioTablet] 同批
/// 拍板、同批废弃）。历史推导：v3 的 10pt 是「右缘与家长图标右缘取齐」，玄参
/// iPad 实测反馈徽章太靠右上，要求移到「今日」pill 右下方红框区，与家长图标
/// 左缘留 ≥16pt。新代码禁止引用。
const double kTodayBadgeRightInsetTablet = 100.0;

/// 圆形等级徽章直径（手机基准；平板一律乘 `uiScaleOf(context)`）。
///
/// 44 → **38**（2026-10-14 下午「摘要 + 点按详情」方案）：徽章降级为**摘要**，
/// 提示文案整体撤出（改由详情卡承载），只剩「圆徽 + 称号 + 细进度条」三件，
/// 故圆徽可以随之收紧，胶囊高度从 54pt 降到 ≈44pt。
/// ⚠️ 未解锁符号 **[kLevelLockedFontSize]** 与 **[kLevelLockedBgDiameter]** 不随
/// 直径走（圆底取 `max(直径 − 8, 30)`）⇒ 38pt 圆里的 🌱 仍是 30pt奶油底 + 26pt
/// 符号，**玄参「🌱 太小看不清」的修复没有被稀释**（C65 平板 ×1.3 同理）。
const double kLevelBadgeDiameter = 38;

/// 胶囊圆角（= 胶囊高 / 2 ⇒ 恒为正圆角胶囊；避免各处内联除法）。
///
/// 原写「= [kLevelBadgeDiameter] / 2」，2026-10-14 下午改 = **胶囊高/2**
/// （高度 = 圆徽 + 2×[kLevelBadgePadV] = 38 + 6 = 44 ⇒ 22，数值恰好未变）。
const double kLevelBadgeRadius = 22;

/// 徽章与右侧文字列的水平间距。
const double kLevelBadgeGap = 8;

/// 胶囊内左右 padding（文字不与描边贴边）。
const double kLevelBadgePadH = 10;

/// 胶囊内上下 padding。
///
/// 3pt：气泡总高 = max(圆徽 38, 文案列 ≈22) + 2×3 = **44pt（RenderBox 实测）**，
/// 比上一版（≈54pt）矮 10pt，「标题 pill ↔ 花头顶」墙区余量随之翻倍。
const double kLevelBadgePadV = 3;

/// 胶囊内称号行 ↔ 细进度条的间距。
const double kLevelBadgeTextGap = 3;

/// 未解锁（累计 < 60 分钟）时称号位显示的一行文案。
///
/// 徽章内的**唯一内联文案**，其余称号一律经 `core/i18n/title_l10n.dart` 从 ARB
/// 的 9 条 `shared_title_lv*` 派生（F144 起本常量仅覆盖 zh 兜底口径）。
const String kLevelBadgeLockedTitle = '尚未解锁称号';

/// 整个徽章区的**最大宽度**（安全上界，超出则称号省略）。
///
/// ## 220 → **152** 的账（2026-10-14 下午「摘要」方案，**RenderBox 实测**）
/// 宽度 = 左 padding 10 + 圆徽 38 + 间距 8 + 文案列 max(称号, 进度条 72) + 右 10：
///  · 称号一律 5 个汉字（9 个称号）/ 未解锁行 6 字 → 13pt 字号实测 **≈78pt**；
///  · ⇒ 自然宽度 ≈ **144pt**，上界留 8pt 余量定 152（顺序不得反：先量后定）。
/// 仍远低于气泡区红线 241.2（右缘实测 ≈156pt，见 `today_badge_bounds_test.dart`）。
const double kLevelBadgeMaxWidth = 152;

/// 细进度条宽 / 高 / 圆角（手机基准；**徽章摘要态回归**，2026-10-14 下午）。
///
/// 84 → **72**：跟着称号实测量（78pt）取齐略窄，视觉不与称号行打架。
/// 沿革：2026-10-14 下午一度因「高度预算」移除 → 提示文案撤出后空间返还，
/// 玄参拍板「进度条回归但放在缩小的徽章内」。
const double kLevelBarWidth = 72;
const double kLevelBarHeight = 6;
const double kLevelBarRadius = 3;

/// 称号文案字号（胶囊内唯一一行文字）。
const double kLevelTitleFontSize = 13;

/// 等级数字字号（`Lv.N`，粗体；随圆徽直径等比）。
const double kLevelLabelFontSize = 15;

/// 等级徽章文案前缀（`Lv.` + 数字）。
const String kLevelBadgeTextPrefix = 'Lv.';

/// 未解锁（累计 < 1 小时）时的徽章内替代符号。
///
/// 2026-10-14 玄参反馈「🌱 太小看不清」→ 字号由 18 提到 26，并叠在奶油色圆底上
/// （[kLevelLockedBg] / [kLevelLockedBgDiameter]），视觉「看得清」。
const String kLevelLockedGlyph = '🌱';

/// 未解锁替身符号的字号（18 → **26**）。
const double kLevelLockedFontSize = 26;

/// 未解锁替身符号的**奶油色圆底**直径（手机基准；平板乘 `uiScaleOf`）。
///
/// 玄参「看得清」要求：光靠放大 emoji 在场景插画上仍会糊 → 加一层奶油圆底把
/// 符号「托」起来（与 App 奶油/阳光风同源，不用刺眼纯白）。
const double kLevelLockedBgDiameter = 30;

/// 徽章进度文案模板 · **未解锁**（`{r}` = 距 Lv.1 的剩余时长，`{t}` = Lv.1 称号）。
///
/// ⚠️ **已停用**（2026-10-14 下午「摘要 + 点按详情」）：提示文案从徽章完全撤出，
/// 「还差多久」改由详情卡第二块承载（i18n B3 起走 ARB `shared_level_gap_next`，
/// 入口 `nextLevelGapTextL10n`；原模板常量已在 T05 删除）。
const String kLevelLockedTextTemplate = '再专注 {r} 解锁 Lv.1 · {t}';

/// 徽章进度文案模板 · **已解锁**（`{c}` = 当前累计时长，`{n}` = 下一级，
/// `{r}` = 距下一级的剩余时长）。
///
/// ⚠️ **已停用**（同上）：玄参反馈「累计 8 小时·距 Lv.6 还需 3 小时」在卡片里
/// 断成 2 行难看 —— 徽章回到「摘要」，长文案只在详情卡出现。
/// 口径保留：⚠️ **进度指向下一级，不是下一个称号**（等级与称号已解耦）。
const String kLevelNextLevelTextTemplate = '累计 {c} · 距 Lv.{n} 还需 {r}';

// ── 等级详情卡（点徽章弹出；2026-10-14 下午「摘要 + 点按详情」方案）─────────

/// 详情卡最大宽（pt）。
const double kLevelDetailCardMaxWidth = 310;

/// 详情卡最大高 = 屏高 × 本值（矮屏兜底 scroll）。
const double kLevelDetailMaxHeightRatio = 0.82;

/// 详情卡圆角（马卡龙风大圆角）。
const double kLevelDetailCardRadius = 28;

/// 详情卡内边距。
const double kLevelDetailCardPad = 20;

/// 卡内大号等级圆徽直径（与演出卡 96 / 今日徽章 38 三档互不干扰）。
const double kLevelDetailBadgeDiameter = 72;

/// 卡内「Lv.N」小标签字号。
const double kLevelDetailLabelFontSize = 13;

/// 卡内称号大字字号。
const double kLevelDetailTitleFontSize = 22;

/// 卡内第二块（「距下一级还差 …」/ 满级文案）字号。
const double kLevelDetailBodyFontSize = 14;

/// 圆徽 ↔ 右侧称号列间距 / 第二块与列表的间距。
const double kLevelDetailSectionGap = 14;

/// 9 个称号列表：**每行最小高**（`ConstrainedBox(minHeight:)`，不是固定 `height`）。
///
/// 34 → **44**（C77 称号属性，2026-10-15）：行右侧由「单行 ☀+N」改为
/// **上下两行**「属性徽章（emoji + 增减）+ ☀+N」。
/// 🔴 **必须用 `minHeight` 而非固定 `height`**（C65 教训：固定高会被放大文字撑破）：
/// 平板 `textScaler` 最高 [kTabletTextScaleMax]（1.6）时右侧两行的内在高可能 > 44，
/// 固定 `height: 44` 会 **RenderFlex 纵向 overflow**；`minHeight` 让行随内容增高、零溢出
/// （验收见 `test/m3/level_detail_perk_layout_test.dart`）。
const double kLevelDetailRowHeight = 44;

/// 详情卡属性徽章字号（`👁额外+1` 之类，比称号行 [kLevelDetailRowFontSize] 更小）。
const double kLevelDetailPerkFontSize = 11;

/// 详情卡属性徽章右侧**阳光图标**尺寸（C80：非 ☀ 文字，走 `assets/rewards/sunlight.png`）。
///
/// ⚠️ C61 图形纪律：本值**乘 [uiScaleOf]**（图形不吃 textScaler）；缺图回退
/// `Icons.wb_sunny`（照抄演出卡成例）。尺寸对齐演出卡 `kLevelUpFxSunIconSize` 系。
const double kLevelDetailPerkSunIconSize = 12;

/// 9 个称号列表：左侧节点圆牌尺寸。
const double kLevelDetailRowChipSize = 26;

/// 9 个称号列表：称号字号。
const double kLevelDetailRowFontSize = 13;

/// 详情卡第二块文案模板 · **非满级**（`{n}` = 下一级，`{r}` = 该级门槛分钟 − 累计
/// 有效分钟，即 `FocusLevelProgress.minutesToNext`，由 `progressOf` 纯派生）。
///
/// 🔑 距下一级 = 下一级门槛 − 累计（`C74` 40 档门槛见
/// [kFocusLevelThresholdMinutes]），UI **不得另写算式**（S14：逻辑单点）。
///
/// ⚠️ i18n B3（T05）：**模板常量已删除**（原来叫 `kLevelDetailNextTextTemplate`）。
/// 文案改由 ARB key `shared_level_gap_next`（`距 Lv.{n} 还差 {duration}`）承担，
/// 装配入口 `core/i18n/domain_text_l10n.dart` 的 `nextLevelGapTextL10n`。
/// 留本条注释只为解释「算式在领域层、文案在 ARB」这条分工。

/// 信息型/提醒弹窗的**确认按钮**文案（C81：锁标升级提示卡「知道了」）。
const String kLevelDetailHintConfirmText = '知道了';

/// 详情卡属性锁标点按弹出的**升级提示卡**文案（C81 ①：只提示、**不跳转**）。
///
/// 孩子端详情卡属性锁标态点按 → 弹 `AlertDialog` 显示本句；**不** pop 详情卡、
/// **不** push 购买页（V3-Q1 由此结案：`/parent/premium` 对孩子端不可达）。
const String kPremiumUpsellHintText = '请升级到完整版本功能';

// ── 升级演出卡（LevelUpFxOverlay）文案与尺寸（同样单点收口）─────────────────

/// 升级演出卡顶部胶囊标题（只在**称号节点**出现）。
const String kLevelUpFxTitle = '解锁新称号！';

/// 一次解锁多个称号时的副标题模板（`{n}` = 本轮解锁称号数）。
const String kLevelUpFxMultiTemplate = '连升 {n} 个称号！';

/// **普通升级**（非称号节点）的卡顶部胶囊标题。
///
/// C74 §6 修订二：普通升级**也播演出**（`defaultLevelUp` 素材），但**不发阳光、
/// 不写账本** —— 故标题只说「升级」，绝不出现阳光字样。
const String kLevelUpFxLevelTitle = '升级啦！';

/// 一次跨过多个普通等级时的副标题模板（`{n}` = 本轮前进的等级数）。
const String kLevelUpFxLevelMultiTemplate = '连升 {n} 级！';

/// 卡片内的大号等级徽章直径（手机基准；平板乘 `uiScaleOf(context)`）。
const double kLevelUpFxBadgeDiameter = 96;

/// 卡内等级文案字号。
const double kLevelUpFxLevelFontSize = 18;

/// 卡内称号字号。
const double kLevelUpFxTitleFontSize = 22;

/// 卡内「+N ☀」字号。
const double kLevelUpFxAmountFontSize = 22;

/// 卡内阳光图标尺寸（素材图不吃 textScaler → 显式乘 `uiScaleOf`）。
const double kLevelUpFxSunIconSize = 26;

/// 卡内**序列帧舞台**边长（正方形；手机基准，平板乘 `uiScaleOf`）。
///
/// 与成长演出卡同款「金色径向柔光 + 内含正方形播放区」布局
/// （`kGrowFxInnerRadius` 圆角、`kGrowFxGlowCore/Edge` 渐变），保证两套演出视觉一致。
const double kLevelUpFxStageSize = 150;

// ───────────────────────────────────────────────────────────────────────────
// C77 · 称号专属属性（玄参 2026-10-15 拍板；**对 C74 §5「不影响任何玩法数值」的
//       有意识修订**，已随本批落 `口径裁定表_v1.md` C77）
//
// 口径（读码实测，唯一真源 = 阶段 5 PRD §1.3；⚠️ **节点已按 C78 重排**：护眼前置
// Lv.1、其余 8 条顺延一位，9 条属性内容与数值一字不变）：
//   ① Lv.1  专注小萌芽 → 护眼完成奖励 +1    （kEyeCareRewardSunlight 基础值 C78 后 2，+1 → 3）
//   ② Lv.5  专注小苗苗 → 浇水消耗 −1        （kPlantWaterCost 5→4）
//   ③ Lv.10 静心小书童 → 施肥消耗 −2        （kPlantFertilizeCost 10→8；B13.26 原表 −1）
//   ④ Lv.15 时光小卫士 → 除草奖励 +1        （kGardenWeedReward 1→2）
//   ⑤ Lv.20 专心小骑士 → 除虫奖励 +1        （kGardenPestReward 2→3）
//   ⑥ Lv.25 守时小星使 → 开花即时阳光 +5    （kBloomInstantSunlight 6→11 / 精品 10→15；
//                                             B13.26 原 C91 +2）
//   ⑦ Lv.30 专注小法师 → 晨露阳光 +5/条     （加在折损之后；见 dewSunlightOf；B13.26 原 C91 +2）
//   ⑧ Lv.35 星辰守护者 → 花盆扩容消耗 −20   （B13.23 梯度价 100/200/300 → 80/180/280）
//   ⑨ Lv.40 时光大贤者 → 铲除退款 +20       （kShovelRefundCommon/Premium 150/250→170/270）
//
// 🔴 四条硬纪律（P1~P5）：
//   · **单次一律 ±1**（仅 ⑧⑨ 两条一次性项用小幅定量）；绝不引入乘法/加速/花期变更；
//     ⚠️ 例外记录：⑥⑦ C91（+1→+2）、B13.26（玄参 2026-11-15：③ −1→−2、⑥⑦ +2→+5）——
//     玄参拍板调档合法，「±1」仅是初始取值习惯、非永久约束；
//   · **9 条零重复**：同一常量不在两条里出现，**禁止「再 −1」叠加式写法**；
//   · 属性 = `f(当前称号)` **纯派生**（`perkOfLevel(levelOfMinutes(totalFocusMinutes))`），
//     **不新增表 / 不加列，`schemaVersion` 不因本属性变更**（当前 25，C79 起）；
//   · 🔴 C80 修订（废止 P4）：9 条属性 **premium 专享**（`FeatureKey.titlePerks` 门控，
//     free → none）；等级 / 称号本身仍免费（C74 §4 修订）。
//
// 取值/接线实现真源：`docs/称号属性_v1_系统设计.md`；纯函数落 `lib/domain/services/plant_perk.dart`。
// ───────────────────────────────────────────────────────────────────────────

/// ① 护眼完成奖励加成（**Lv.1 · 专注小萌芽**，C78 前置；原 Lv.30）。
const int kPerkEyeCareBonus = 1;

/// ② 浇水消耗减免（**Lv.5 · 专注小苗苗**，C78 前原 Lv.1）。
const int kPerkWaterDiscount = 1;

/// ③ 施肥消耗减免（**Lv.10 · 静心小书童**，C78 前原 Lv.5）。
///
/// 🔴 **B13.26 修订（玄参 2026-11-15 拍板）**：−1 → **−2**（施肥 10→8 ☀；
/// 单点真源 `kPlantPerkPerTitleNode` 同步，测试随改）。
const int kPerkFertilizeDiscount = 2;

/// ④ 除草奖励加成（**Lv.15 · 时光小卫士**，C78 前原 Lv.10）。
const int kPerkWeedBonus = 1;

/// ⑤ 除虫奖励加成（**Lv.20 · 专心小骑士**，C78 前原 Lv.15）。
const int kPerkPestBonus = 1;

/// ⑥ 开花即时阳光加成（**Lv.25 · 守时小星使**，C78 前原 Lv.20）。
///
/// 🔴 **C91 修订（玄参 2026-10-19 拍板）**：+1 → **+2**（花开奖励加成翻档）。
/// 🔴 **B13.26 修订（玄参 2026-11-15 拍板）**：+2 → **+5**（绽放 6→11 / 精品 10→15 ☀；
/// 单点真源 `kPlantPerkPerTitleNode` 同步，测试随改）。
const int kPerkBloomInstantBonus = 5;

/// ⑦ 晨露阳光加成（**Lv.30 · 专注小法师**，C78 前原 Lv.25；**加在折损之后**，见 `dewSunlightOf`）。
///
/// 🔴 **C91 修订（玄参 2026-10-19 拍板）**：+1 → **+2**（语义 = **折损后** +2，
/// 「先折损后加成」顺序不变）。
/// 🔴 **B13.26 修订（玄参 2026-11-15 拍板）**：+2 → **+5**（折损后 +5 ☀；
/// 单点真源 `kPlantPerkPerTitleNode` 同步，测试随改）。
const int kPerkDewBonus = 5;

/// ⑧ 花盆扩容消耗减免（Lv.35 · 星辰守护者；一次性项）。
const int kPerkExpandDiscount = 20;

/// ⑨ 铲除退款加成（Lv.40 · 时光大贤者；一次性项）。
/// 🔴 `base == 0`（免费首株）**不加成**，天然防「免费种 → 铲」刷分（见 `shovelRefundOf`）。
const int kPerkShovelRefundBonus = 20;

/// 9 称号节点属性的 **emoji**（索引与 [kFocusLevelTitleLevels] 一一对应；
/// 🔴 C78 重排后与 `kPlantPerkPerTitleNode` **同索引对齐**）。
///
/// 🔴 **C91 修订（玄参 2026-10-19 拍板）**：铲除 emoji ⛏️ → **🗑️**（钉耙意象
/// 与「铲除退款」不匹配且渲染不稳；施肥 🌾 维持不动）。
const List<String> kPerkEmojis = <String>[
  '👁', // Lv.1  护眼 +1
  '💧', // Lv.5  浇水 −1
  '🌾', // Lv.10 施肥 −2（B13.26）
  '🌿', // Lv.15 除草 +1
  '🦗', // Lv.20 除虫 +1
  '🌻', // Lv.25 绽放 +5（C91 +2；B13.26 → +5）
  '🌤', // Lv.30 晨露 +5（C91 +2；B13.26 → +5）
  '🪴', // Lv.35 扩容 −20
  '🗑️', // Lv.40 铲除 +20（C91：⛏️ → 🗑️）
];

// ── 9 称号节点属性的「名称」已迁出本文件（i18n B3 · T05）───────────────────────
//
// 迁移前这里是 `const List<String> kPerkNames`（9 条中文：护眼 / 浇水 / … / 铲除），
// 由 `domain/services/plant_perk.dart` 的 `perkNameOfTitleNode` 派生上屏（详情卡属性行
// 「👁 护眼 +1 ☀」）—— 领域层因此间接持有 CJK。
//
// 现在：文案在 ARB `shared_perk_name_*`（9 个 key），UI 侧入口
// `core/i18n/domain_text_l10n.dart` 的 `perkNameOfTitleNodeL10n(nodeLevel, l10n)`。
// **索引对齐关系不变**：9 个 key 的顺序 = [kFocusLevelTitleLevels] 的顺序
// = [kPerkEmojis] / `kPlantPerkPerTitleNode` 的顺序（勿重排，重排即错位）。

/// 升级演出卡「本称号专属」行模板（`{text}` = 属性摘要，i18n B3 起见 `core/i18n/domain_text_l10n.dart` 的 `perkSummaryTextL10n`）。
const String kLevelUpFxPerkTemplate = '本称号专属：{text}';

/// 升级演出卡属性行**免费锁标尾缀**（C80 P0-7，PM 裁定措辞「付费解锁」）。
///
/// 免费档在 [kLevelUpFxPerkTemplate] 装配结果后拼接（单点常量，禁页面内联）；
/// 付费档不拼接（与 C78 现状逐字节一致）。
const String kLevelUpFxPerkLockedSuffix = ' · 🔒付费解锁';

/// 称号属性读取的**等待上限**（`currentPlantPerkProvider` 用）。
///
/// 正常路径 = 一次 `totalStats()` 仓储查询（毫秒级）；**仅在仓储不可用 / 极慢时**
/// 超时兜底为 [PlantPerk.none]（不虚报、**绝不卡主线程 / 卡 UI 流程**，Q-E）。
/// 2s 远大于正常查询耗时，故正常使用零影响。
const Duration kPlantPerkProviderTimeout = Duration(seconds: 2);

/// 「读当前孩子档案」的**等待上限**（C90 期 2 第二批：child_profile_page /
/// childAgeTierProvider / PlantGrowthService 档位解析用，仿
/// [kPlantPerkProviderTimeout] 的 Q-E 有界等待纪律）。
///
/// 正常路径 = 一次 child_profiles 主键查询（毫秒级）；**仅在档案源不可用 / 极慢**
///（如测试环境未注入内存库、真实库 Lazy open 被平台通道缺失挂起）超时回退空档案，
/// **绝不把「读档案」变成会挂住 UI 流程的 await**。200ms 远大于正常查询耗时。
const Duration kChildProfileReadTimeout = Duration(milliseconds: 200);

// ───────────────────────────────────────────────────────────────────────────
// 花园天气系统 · 日型参数（玄参 2026-11-02 终裁 v6.1，**删高温后的 9 日型表**）
//
// 口径真源：`docs/天气系统_最终方案.md` §3.1~§3.4 + 玄参 2026-11-02 拍板
// 「**删掉高温**」。🔴 全仓只有 **9 种**日型，**没有 heat**，禁止再加回来
// （单测 `test/m3/weather_system_test.dart` 有守卫：values.length == 9 且无 'heat'）。
//
// 生成方式（§3.1，**确定性纯函数、禁用 Random**）：
//   dayKey = 'yyyy-MM-dd'（孩子设备本地自然日，时分秒无关）
//   seed   = FNV-1a 32bit(dayKey + [kWeatherSaltV1])
//   u      = seed / 2^32                              → [0,1)
//   bucket = 按累计权重落桶（权重合计恒为 100，故权重数值即概率百分位）
//   软约束（仍在纯函数内，不改 u / 不引入随机）：
//     ① 同一日型不得连续出现 3 天       → 命中则顺延到下一桶（回绕）
//     ② **同一种**极端不得连续两天      → 命中则顺延到下一桶（回绕）
//        ⚠️ 是「同型」，不是「任何两种极端」：后者会让极端占比数学上掉到
//        1/6 ≈ 16.67%，与玄参「极端 20% 概率保持不变」互斥（2026-11-02 裁定：
//        让约束、不让概率）。干旱→暴雨 允许；干旱→干旱 才重选。
//
// 实现落点：`lib/domain/services/weather_system.dart`
// （[WeatherKind] / [WeatherDay] / `WeatherSystem`）。
//
// 🔴 权重合计**必须恒等于 100**（单测钉死）；改权重 = 改概率 = 改经济学，须走裁定。
// 🔴 温和 5 种加权 `g` **精确 = 1.0000**（玄参要的「温和月不吃亏」，G2），
//    改任一温和乘数前先手算：20g₁ + 14g₂ + 18g₃ + 14g₄ + 14g₅ ≡ 80.00。
// ───────────────────────────────────────────────────────────────────────────

/// 天气哈希**固定 salt**（方案 §3.1）。
///
/// 🔴 **跨版本不得改动**：改了等于给所有设备**重排历史天气** —— 同一台设备
/// 「昨天是暴雨、今天回看昨天变晴天」，历史惩罚记录（账本已按当日日型扣过进度）
/// 与当前展示会永久对不上，且无法迁移修复。
const String kWeatherSaltV1 = '|weather|v1';

/// 天气日历的**锚点日**（年/月/日三个整数，`DateTime` 无常量构造故拆开写）。
///
/// 软约束需要「昨天 / 前天」的结论，而结论本身又依赖它们的前一天 —— 为了让
/// **同一天的日型与「谁先被查询」无关**（可重放、跨会话一致），链条必须有一个
/// **绝对起点**：锚点日之前的日子按**裸桶**（只落权重、不套软约束）取值，
/// 锚点日起逐日按 §3.1 全规则推进。
///
/// 取 **2000-01-01** 的两条理由：
///  ① 早于产品可能产生的任何真实数据（本作 2026 年上线），裸桶区只存在于虚构的过去；
///  ② 与分布单测的取样区间起点**重合** —— 被断言的每一天都在约束生效区内，
///     测试覆盖 = 生产覆盖，不存在「测的是 A 口径、跑的是 B 口径」。
/// 代价：冷缓存首次查询要补算「锚点 → 目标日」这一串（见 `WeatherSystem` 的缓存与
/// 逐日正向回填设计），约一万天的量级，一次性开销。
const int kWeatherCalendarEpochYear = 2000;

/// 天气日历锚点日 · 月（见 [kWeatherCalendarEpochYear]）。
const int kWeatherCalendarEpochMonth = 1;

/// 天气日历锚点日 · 日（见 [kWeatherCalendarEpochYear]）。
const int kWeatherCalendarEpochDay = 1;

/// 软约束顺延时的**最大尝试次数**（= 日型总数 9，即最多把 9 个桶全试一遍）。
///
/// 数学上必然在 9 次内命中：极端被约束 ② 挡住时温和 5 种最多只有 1 种被约束 ①
/// 挡住（温和 → 温和 → 温和 才违 ①），故至少 4 个合法桶。**超限是理论不可达分支**，
/// 兜底返回原桶（宁可偶发违约束，也不死循环）。
///
/// ⚠️ 逐月表上线后本条仍成立：[kWeatherWeightsByMonth] 的**每一行前 5 列（温和）
/// 全为正**，故「至少 4 个合法桶」与月份无关（权重为 0 的极端桶被 [_pickKind]
/// 的 `w[bucket] > 0` 跳过，只会让可选项更少一点点，不会击穿 4 个温和桶的下界）。
const int kWeatherRebucketMaxAttempts = 9;

/// 日型内存缓存的**条目上限**（纯性能设施，不参与口径）。
///
/// 时间序访问时缓存里恒有「昨天 / 前天」，命中率接近 100%；上限存在的意义只是
/// 「不给长寿进程留无界内存」。超限按**插入顺序（FIFO）淘汰最旧一条** ——
/// 选 FIFO 而不是清空，是因为顺序回看只需要最新的两条，FIFO 天然保住它们。
const int kWeatherCacheMaxEntries = 4096;

/// 成长结算的**天气 / 惩罚预取窗口**（自然日，方案 §11.4 第 3 条）。
///
/// `tickAll` 只会为「最近 N 个自然日」预取天气表与惩罚账本，`_advanceGrowth`
/// 的日结循环再从中取数。
///
/// 取值依据（🔴 2026-11-02 产品校准 v6.2：此前这里写的「精品复开花 68 天」是**错的**）：
/// 最长跨度是**精品首花·零养护·B 口径** —— 设计值 **66.48 天**（v6.4 逐月权重
/// 表上线后；旧全年表下是 69.12），单起点整数天最差按旧包络 **77 天**（§5.4.1 实测表，
/// 新常量下须重扫）；精品复开花只有 21.78~24.68 天，第 68 天那个数
/// 属于「精品首花基准口径」。90 天对 77 天留约 17% 余量。
///
/// 🔴 **窗口常量不因 v6.4 的设计值下移而回收**：本值是按「最坏情形 +17% 余量」
/// 一次定死的下限保证，不是「当前最长跨度 × 系数」。等 A6 期把单起点整数天包络
/// 按新常量重扫完之后，若最差仍显著低于 77，才可以单独评估是否下调。
///
/// ⚠️ 实现上本值是**下限保证**、不是上限截断（窗口起点取 `min(..., now − 本值)`）。
/// 若将来新增「更慢」的物种档位，本值必须同步放大；但**不许**靠把它改成 `max`
/// （真正的上限截断）来省事 —— 那会让超窗的日子查不到账本事实，退化成
/// 「无天气（`g = 1.0`）+ 一个动作都没做（罚满 2pp）」的**静默错结算**。
const int kWeatherGrowthLookbackDays = 90;

// ── 权重（合计 100，权重即概率百分位）───────────────────────────────────────
//
// 🔴 下面这 9 个常量是**年度名义基准**（≈ 12 个月均值），只服务
//    `WeatherSystem.weightOf` 与派生经济量（E[g] / E[w] / E[f]）；
//    **逐月真实取值**见 [kWeatherWeightsByMonth]（下标 = 月份 − 1）。
//
// 温和 5 种 = 20 + 14 + 18 + 14 + 14 = 80
// 极端 4 种 =  3 +  8 +  5 +  4      = 20
// 🔴 2026-11-05 玄参裁定「干旱只在 5-9 月」⇒ 逐月权重表上线，年度基准随之重配：
//    干旱 7 → 3、大风 5 → 8、暴雨 3 → 4（极寒 5 不变），极端仍合计 20。
// 🔴 温和 5 个常量**一个都不许动**（20/14/18/14/14）：`14×0.93 + 14×1.03` 与
//    其余三档让「温和加权 g = 1.0000」**精确**成立，动一下就是 0.99875，G2 立刻红。

/// 天气权重 · 阳光明媚（温和，§3.2）
const int kWeatherSunnyWeight = 20;

/// 天气权重 · 微风（温和，§3.2）
const int kWeatherBreezeWeight = 14;

/// 天气权重 · 多云（温和，§3.2）
const int kWeatherCloudyWeight = 18;

/// 天气权重 · 阴天（温和，§3.2）
const int kWeatherOvercastWeight = 14;

/// 天气权重 · 小雨（温和，§3.2；唯一一个会压低浇水额度的温和日）
const int kWeatherLightRainWeight = 14;

/// 天气权重 · 干旱（极端，§3.3；**年度基准 3**）
///
/// 🔴 逐月口径见 [kWeatherWeightsByMonth]：干旱**只在 5-9 月出现**
/// （玄参 2026-11-05 裁定），其余 7 个月权重为 0。
const int kWeatherDroughtWeight = 3;

/// 天气权重 · 大风（极端，§3.3；**年度基准 8**）
const int kWeatherWindWeight = 8;

/// 天气权重 · 极寒（极端，§3.3；**年度基准 5**）
const int kWeatherColdWeight = 5;

/// 天气权重 · 暴雨（极端，§3.3；**年度基准 4**）
const int kWeatherRainstormWeight = 4;

/// **逐月权重表**（12 行 × 9 列，`const` 单点真源）。
///
/// 列顺序 = `WeatherKind.index`
/// （sunny / breeze / cloudy / overcast / lightRain / drought / wind / cold / rainstorm）；
/// 下标 = **月份 − 1**（1 月 → 第 0 行）。
///
/// 三条硬约束（`test/m3/weather_season_test.dart` 逐行钉死）：
///  ① 每行合计 **100**（权重即概率百分位，落桶算法依赖这一点）；
///  ② 每行前 5 列（温和）合计 **80**、后 4 列（极端）合计 **20**
///     ⇒ 「极端 20% 概率」是按月成立的，不是只按年成立；
///  ③ **干旱只在 5-9 月**（玄参 2026-11-05 裁定，北方季节实际 ⇒ 5-9 月才是旱季）。
///
/// ⚠️ 年度名义基准（`kWeather*Weight` 那 9 个常量）是这 12 行的**列均值**，
/// 与逐月值不必逐位相等（最大差 1.25pp，在 lightRain 列）—— 两者语义不同，
/// 派生经济量用年度基准，逐日判定用本表。
const List<List<int>> kWeatherWeightsByMonth = <List<int>>[
  <int>[28, 12, 21, 13, 6, 0, 3, 17, 0], // 1 月
  <int>[28, 12, 20, 13, 7, 0, 4, 16, 0], // 2 月
  <int>[19, 18, 17, 15, 11, 0, 20, 0, 0], // 3 月
  <int>[19, 17, 16, 15, 13, 0, 16, 0, 4], // 4 月
  <int>[18, 17, 16, 14, 15, 8, 8, 0, 4], // 5 月
  <int>[11, 11, 18, 21, 19, 8, 4, 0, 8], // 6 月
  <int>[11, 10, 17, 20, 22, 7, 3, 0, 10], // 7 月
  <int>[10, 11, 18, 20, 21, 7, 3, 0, 10], // 8 月
  <int>[22, 15, 18, 11, 14, 8, 4, 0, 8], // 9 月
  <int>[24, 15, 19, 11, 11, 0, 12, 3, 5], // 10 月
  <int>[24, 16, 20, 12, 8, 0, 11, 9, 0], // 11 月
  <int>[28, 12, 21, 13, 6, 0, 4, 16, 0], // 12 月
];

// ── 乘数 g（自然生长）/ w（浇水）/ f（施肥）──────────────────────────────────
//
// 🔴 温和 5 种加权 g（**年度名义口径**，G2 断的就是这个）
//    = (20×1.05 + 14×1.02 + 18×0.96 + 14×0.93 + 14×1.03) / 80
//    = 80.00 / 80 = **1.0000**（精确）
//    🔴 **G2 是年度口径，不是逐月**（玄参 2026-11-06 裁定，方案 §2.7 裁定 7）。
//    逐月按 [kWeatherWeightsByMonth] 各行自己的温和权重算，值是
//    **0.98938（6 月，−1.06%）~ 1.00413（9 月，+0.41%）**：6/7/8 三个月
//    低于 1.0（夏晴少、云雨多，而 5 个 g 乘数是常量），其余月份在 ±0.2% 内。
//    ⇒ 这是季节化的**直接代价，不是缺陷**，**不许用调这 5 个乘数的方式去「修」**
//      （一改，年度 1.0000 那条精确性就破，G2 反而真的失守）。
//    ⇒ 也**不许再写「G2 每月成立 / 温和加权每月 1.0」**，那是表述错误。
// 🔴 极端 4 种加权 g = (3×0.20 + 8×0.95 + 5×0.85 + 4×0.80) / 20 = 15.65 / 20 = 0.7825
// 🔴 E[g] = 0.80×1.0000 + 0.20×0.7825 = **0.9565**（天气净拖慢自然生长 4.35%）
//    E[w] = **0.9810**，E[f] = **0.9544**（三个派生量单测钉死 1e-9）
//    ⚠️ 这三条是**年度名义值**（由上面 9 个 `kWeather*Weight` 常量派生，测试断这个）。
//    若改用逐月表 12 列平均算，真值偏差 ≤0.68pp：E[g] 0.9540 / E[w] 0.9878 /
//    E[f] 0.9551 —— 差来源是「列均值本身不等于常量」（小雨列均值 12.75 vs 常量 14，
//    最大差 1.25pp）。**对账一律用名义口径**，见方案 §3.4 的名义/真值对照表。

/// 阳光明媚 · 自然生长乘数 g（温和合计 g 加权 = 1.0000 的第一块）
const double kWeatherSunnyGrowthFactor = 1.05;

/// 阳光明媚 · 浇水乘数 w
const double kWeatherSunnyWaterFactor = 1.10;

/// 阳光明媚 · 施肥乘数 f
const double kWeatherSunnyFertilizeFactor = 1.05;

/// 微风 · 自然生长乘数 g
const double kWeatherBreezeGrowthFactor = 1.02;

/// 微风 · 浇水乘数 w
const double kWeatherBreezeWaterFactor = 1.00;

/// 微风 · 施肥乘数 f
const double kWeatherBreezeFertilizeFactor = 1.00;

/// 多云 · 自然生长乘数 g
const double kWeatherCloudyGrowthFactor = 0.96;

/// 多云 · 浇水乘数 w
const double kWeatherCloudyWaterFactor = 0.95;

/// 多云 · 施肥乘数 f
const double kWeatherCloudyFertilizeFactor = 0.98;

/// 阴天 · 自然生长乘数 g
const double kWeatherOvercastGrowthFactor = 0.93;

/// 阴天 · 浇水乘数 w
const double kWeatherOvercastWaterFactor = 0.90;

/// 阴天 · 施肥乘数 f
const double kWeatherOvercastFertilizeFactor = 0.95;

/// 小雨 · 自然生长乘数 g（**温和偏正面**：×1.03）
const double kWeatherLightRainGrowthFactor = 1.03;

/// 小雨 · 浇水乘数 w（额度已压到 1 次，「只能浇 1 次」本身就是主约束，故不再重罚）
const double kWeatherLightRainWaterFactor = 0.65;

/// 小雨 · 施肥乘数 f
const double kWeatherLightRainFertilizeFactor = 0.90;

/// 干旱 · 自然生长乘数 g（极端最狠的一档：几乎停长）
const double kWeatherDroughtGrowthFactor = 0.20;

/// 干旱 · 浇水乘数 w（×3.00：**浇水变成救命**，孩子端最强的一次正反馈）
const double kWeatherDroughtWaterFactor = 3.00;

/// 干旱 · 施肥乘数 f
const double kWeatherDroughtFertilizeFactor = 0.60;

/// 大风 · 自然生长乘数 g
const double kWeatherWindGrowthFactor = 0.95;

/// 大风 · 浇水乘数 w
const double kWeatherWindWaterFactor = 0.90;

/// 大风 · 施肥乘数 f
const double kWeatherWindFertilizeFactor = 0.80;

/// 极寒 · 自然生长乘数 g
const double kWeatherColdGrowthFactor = 0.85;

/// 极寒 · 浇水乘数 w
const double kWeatherColdWaterFactor = 1.10;

/// 极寒 · 施肥乘数 f（**×1.50：施肥保暖**，极端里唯一的高倍施肥）
const double kWeatherColdFertilizeFactor = 1.50;

/// 暴雨 · 自然生长乘数 g
const double kWeatherRainstormGrowthFactor = 0.80;

/// 暴雨 · 浇水乘数 w（额度为 0，本乘数只在「雨水代劳」口径里被读数）
const double kWeatherRainstormWaterFactor = 0.40;

/// 暴雨 · 施肥乘数 f
const double kWeatherRainstormFertilizeFactor = 0.30;

// ── 浇水 / 施肥额度（§3.2 / §3.3）─────────────────────────────────────────────

/// 默认**浇水额度**（温和 4 种 + 极端 4 种中的 3 种，均 3 次）——
/// §3.5 硬纪律：天气**只改乘数、不改额度**（小雨 / 暴雨是仅有的两个例外）。
const int kWeatherDefaultWaterQuota = 3;

/// 默认**施肥额度**（全部 9 种日型都是 1 次，含暴雨）
const int kWeatherDefaultFertilizeQuota = 1;

/// 小雨 · 浇水额度（3 → **1**）：温和日里唯一压额度的一个，
/// 给「雨水代劳」一个 14% 的**日常出口**，而不是只在 3% 的暴雨里出现。
const int kWeatherLightRainWaterQuota = 1;

/// 暴雨 · 浇水额度（**0**）：雨水代劳，孩子当天不能浇水（详见
/// [kWeatherRainstormWaterBonusPp]）。
const int kWeatherRainstormWaterQuota = 0;

/// 暴雨 · **雨水代劳的自动进度**（单位 = 百分点 pp，1.00pp = 0.01 进度）。
///
/// 额度为 0 的那天不能什么都不长，故按「一场雨顶一次浇水」给 1.00pp 自动进度；
/// 这是纯收益项，与 `f`（施肥乘数 ×0.30）的惩罚分开记，互不抵消。
const double kWeatherRainstormWaterBonusPp = 0.01;

// ── 道具 refType（§4.1）───────────────────────────────────────────────────────
//
// 🔴 终裁：**一个天气一个 refType**（不是 `refType='shelter'` + refId 区分）。
// 理由：同一天买两种棚时，同一 refType + 不同 refId 在账本里无法区分；
// 四个 refType 则天然「一行一物」，且既有
// `countByRefTypeAndRefIdOnDay(refType, 'garden', day)` 直接可用。
// 🔴 禁止为此给 `SunlightRepository` 加任何接口方法（全仓约 45 处测试假实现）。

/// 道具 refType · 遮阳棚（护 **干旱**）
const String kWeatherShelterRefTypeShade = 'shelter_shade';

/// 道具 refType · 挡风板（护 **大风**）
const String kWeatherShelterRefTypeWind = 'shelter_wind';

/// 道具 refType · 保温棚（护 **极寒**）
const String kWeatherShelterRefTypeWarm = 'shelter_warm';

/// 道具 refType · 遮雨棚（护 **暴雨**）
const String kWeatherShelterRefTypeRain = 'shelter_rain';

/// 道具 `refId`（**按园买、不按盆买**：一棚护全园，这是 10☀ 定价成立的前提）
const String kWeatherShelterRefId = 'garden';

/// 单件道具价格（☀/天/园，§4.1；4 种同价）
const int kWeatherShelterPrice = 10;

/// 极端天气惩罚 · **B 口径（严格，默认）**：每个未做动作**各**罚 1pp（进度单位）。
///
/// §5.1 / §5.2：干旱 =「浇水 ≥1」+「遮阳棚」两项、暴雨 =「施肥 ≥1」+「遮雨棚」
/// 两项、大风 / 极寒 = 各只看棚一项；温和 5 种恒 0。
/// 期望 = 1% × (7×2 + 5 + 5 + 3×2)% = **0.30pp/天**（删高温前 0.32）。
/// 判定单点：`WeatherGrowthMath.penaltyOf`（调用方负责 `progress.clamp(0, 1)`，
/// P1 纪律：进度不为负、不加字段）。
///
/// A 口径（宽松：每极端日**最多**罚 1pp，期望 0.20pp/天）**只记录不实现**：
/// A 会让「两个动作只做一个」与「一个都不做」等价，孩子学不到「棚和浇水是
/// 两件事」（§5.2 建议取 B 的原话）。
const double kWeatherPenaltyPerMissingItem = 0.01;

// ───────────────────────────────────────────────────────────────────────────
// 花园守卫 · 向日葵守卫者 · 打偷菜贼
// 真源：`docs/花园守卫_向日葵守卫者_增量PRD_v2.md` §6（玄参 2026-11-08 拍板 v2）。
//
// 🔴 单点收口：本段之外不得出现任何同义字面量。
// 🔴 所有概率 / 区间 / 封顶值都在本段具名，纯函数里**不许**写魔法数字。
// 🔴 三个 refType 字符串一经写入即冻结（append-only 对账源）。
// 🔴 本段**只加不改**：不触碰任何既有常量（kTodayCardTopRatio / kPlantWaterCost /
//    kValidFocusMinutes / kCompletionRateThreshold … 全部原样）。
// ───────────────────────────────────────────────────────────────────────────

// ── 触发 / 频次 ──────────────────────────────────────────────────────────

/// 每日小偷只数（恒 1；0 点生成，次日 0 点过期）。单位：只/天。
///
/// 全园无存活株时**不生成**（胶囊零占位），故本值只是「有存活株时的上限」。
const int kGuardThiefPerDay = 1;

/// 确定性随机盐（seed = dayKey + childId + 本值 [+ 通道后缀]）。
///
/// 单位：无语义。🔴 **跨版本不得改动**：改掉会让「同一历史日」的掉落结果不可
/// 重放（调试面板的「强制出贪婪鼬」也就失去意义）。
const String kGuardDaySaltV2 = '|guard|v2';

/// 不处理时的结算窗口上限（天）。单位：天。
///
/// =1 ⇒ 离线一周回来也只罚 1 天，**绝不叠加**（PRD §3.6 / 验收 A8）。
const int kGuardSettleMaxDays = 1;

// ── 成本 ─────────────────────────────────────────────────────────────────

/// 完成 1 次「有效专注」获得的能量。单位：点。
///
/// 「有效」的判定单点 = `domain/services/focus_validity.dart`（PRD §3.3）。
const int kGuardEnergyPerFocus = 1;

/// 每日能量上限 · **免费档**。单位：点/天。
///
/// 🔴 B13.8（玄参拍板）：「免费用户是 1 个能量球」—— 免费档每天最多攒
/// 1 颗；第 2 颗在 UI 上显示锁标（C81 提示卡「完整版每天有 2 颗能量点哦」，
/// 无购买入口；B13.9 起锁标下的小字已删，措辞统一「完整版」）。
const int kGuardEnergyDailyMaxFree = 1;

/// 每日能量上限 · **完整版**。单位：点/天。
///
/// 原 D4 决策的「2 点冗余」口径归完整版：1 只贼只需 1 点 → 留 1 点冗余，
/// 跨天时序 / 专注记录晚落盘时不会把孩子逼到「被迫花阳光支付」。
const int kGuardEnergyDailyMaxPremium = 2;

/// 无能量时的支付价。单位：☀/次。
///
/// 🔴 2026-11-12 玄参裁定：**5 → 10**（= 两次浇水）。目的：抬高「无能量时花阳光
/// 请战士」的代价，倒逼孩子去专注攒能量点而不是随手花阳光。所有展示文案（确认卡 /
/// 教学提示 / 能量说明）一律吃本常量参数化，改这一处即全局同步。
const int kGuardPayCost = 10;

/// 免罚线：无能量 **且** 余额 < 本值 → 当天不结算损失（决策 D3）。
///
/// 单位：☀。理由：刚花 300☀ 种下植株后余额常偏低，此时再罚 = 落井下石。
/// 🔴 2026-11-12 玄参裁定：**回退 10 → 5**（「付不起 10 ☀ 的孩子当天直接顶班、
/// 不罚款，提醒他去专注就行，没必要别的动作」）。实际判定走
/// `balance >= [kGuardPayCost]`（见 `GuardService.resolve`），本常量是 D3 的
/// 文档口径锚点，与判定保持「付不起 = 免罚」同义。
const int kGuardFreeRideBalance = 5;

// ── 小偷（3 种）──────────────────────────────────────────────────────────

/// 小偷权重（顺序 = 馋光鼠 / 食叶虫 / 贪婪鼬），合计必须 = 1.0。
///
/// 单位：概率。0.45 / 0.45 / 0.10：贪婪鼬 10% ≈ 每 10 天 1 次，够稀有到
/// 「遇到会截图」，又不至于一个月见不到。
const List<double> kGuardThiefWeights = <double>[0.45, 0.45, 0.10];

/// 偷阳光区间下限。单位：☀。（馋光鼠 / 贪婪鼬共用）
const int kGuardSunStealMin = 1;

/// 偷阳光区间上限。单位：☀。均值 2 = 一顿浇水的 40%，疼但不疼死。
const int kGuardSunStealMax = 3;

/// 偷成长区间下限。单位：进度比例（0.01 = 1 个百分点 pp）。
///
/// 食叶虫与贪婪鼬**共用**此下限（两者都是「1~N%」口径）。
const double kGuardGrowthStealMinPct = 0.01;

/// 食叶虫 偷成长区间上限。单位：pp。常见档取轻档：1~3% = 1/10 ~ 3/10 个成长日。
const double kGuardGrowthStealMaxPct = 0.03;

/// 贪婪鼬 偷成长区间上限。单位：pp。稀有档取重档：最多半天成长。
///
/// 若上线后觉得太疼，**第一个动作**是把本值改到 0.03（贪婪鼬退化为
/// 「重一点的食叶虫」），不动结构。
const double kGuardSlyGrowthStealMaxPct = 0.05;

/// 🔴 硬约束：每株每天累计被偷上限。单位：pp。
///
/// 不因多天未登录叠加（[kGuardSettleMaxDays]=1 保证只结算 1 天）。
/// `applyGrowthTheft` 用它钳制传入的 pp，**不可删**（PRD §3.5 约束 A）。
const double kGuardGrowthStealPerPlantDailyCap = 0.05;

// ── 掉落：第一步（必得阳光）───────────────────────────────────────────────

/// 必得阳光区间下限。单位：☀。均值 4。
///
/// 🔴 B5b（2026-11-10 玄参拍板）：胜利奖励 1~3 → **3~5** —— 被偷仍 1~3（封顶
/// [kGuardStealDailyCap] = 3）⇒ 净额 ∈ [0, +4]，QA 抓的「最坏净得 −2」根治，
/// 无需结算保底逻辑。
///
/// 🔴 B13.27 增量（C120-13，2026-11-16 玄参拍板「惩罚必达 −3」）：本值同时是
/// **未开火场的固定惩罚额** —— 一枪不发的战局无视当日互斥 / sim 封顶，恒扣
/// [kGuardWinSunMin] ☀（账本实扣 `min(3, 余额)`，绝不产生负余额的 D6 红线不变；
/// 余额不足时卡面仍恒 −3、账本实扣 < 3，边缘已在口径表 C120-13 记录）。
const int kGuardWinSunMin = 3;

/// 必得阳光区间上限。单位：☀。
const int kGuardWinSunMax = 5;

/// 无道具档的保底阳光（= **区间上限** [kGuardWinSunMax]）。单位：☀。
///
/// 🔴 语义裁定（B5b 核对 `guard_math.dart` 实际用法后确认）：本值**同源
/// [kGuardWinSunMax]**、与 [kGuardWinSunMin] 无关 —— 决策 D2 / PRD §3.7 硬约束 B
/// 的口径是「18% 空手档取**区间上限**补偿强负体验」，不是「取下限」。故 win 区间
/// 1~3 → 3~5 后本值同步 3 → 5（`deriveGuardRoll` 的无道具分支原样取它）。
/// 写成派生引用 = 将来再调区间时本值自动跟随，D2 语义永不脱钩。
const int kGuardWinSunNoItem = kGuardWinSunMax;

// ── 掉落：第二步（B13.20 统一券池制，🔴 玄参 2026-11-13 拍板）─────────────
//
// 玄参原话：「免费用户只掉落普通宝箱，概率保持不变，而付费用户可以有30%的概率
// 掉落高级宝箱……普通宝箱里面，不包含免费券，高级宝箱里面才包含免费券」、
// 「普通宝箱也可以统一概率，好管理好计算」。
//
// ## B13.20 口径（取代 B13.5 的两张 8 档概率表）
//  · **普通宝箱**（免费档 100% / 付费档 70%）：首张券从**非免费券池**（5 种：
//    浇水 / 劳动 / 施肥 / 专注加餐 / 专注放大）**等概率**挑；
//    免费档先过 [kGuardDropNothingRateFree] = 30% 无道具闸门，付费档必掉券；
//  · **高级宝箱**（付费档 30%）：首张券从**全券池**（9 种，含 4 张免费券）
//    等概率挑 —— 免费券只在这里出现（通道 `chest_first_pick`，
//    派生在 `domain/services/guard_chest.dart`）；
//  · 旧的 kGuardDropRatesFree / kGuardDropRatesPremium 两张表**整表退役删除**
//    （B13.20 改表 = 历史每天的掉落桶位重掷，玄参已确认接受）。
//
// 🔴 沿革：B13.5 两档表（50%/0% 保底）→ B13.19（免费保底 30%、券库 7 种）
// → **B13.20 统一券池制（券库 9 种）**。

/// 免费档无道具概率 = **30%**（B13.5 定 50%；B13.19 玄参裁定 → **30%**；
/// B13.20 起本闸门只作用于**普通宝箱**的首张券，付费档无此闸门）。
///
/// 🔴 免费档**只掉一张**：30% 的日子无券，另 70% 掉券日掉 1 张——免费档恒普通
/// 宝箱、普通宝箱无双券 ⇒ 免费档双券率恒 0%（Guard-B13.10）。
const double kGuardDropNothingRateFree = 0.30;

/// 完整版档无道具概率 = **0**（普通宝箱也必掉券；玄参 B13.5，B13.20 沿用）。
const double kGuardDropNothingRatePremium = 0.0;

/// 普通宝箱券池内**每张券**的中签率（免费档口径）：(1 − 0.30) ÷ 5 = **0.14**。
///
/// 🔴 B13.20 起 5 种非免费券**等概率**（玄参「统一概率，好管理好计算」），
/// 旧表 22/14/11… 的相对比例废除。付费档普通宝箱无 30% 闸门，每张 = 0.20。
const double kGuardDropRatePerVoucherFree = 0.14;

/// 普通宝箱券池内**每张券**的中签率（付费档口径）：1 ÷ 5 = **0.20**（必掉券）。
const double kGuardDropRatePerVoucherPremium = 0.20;

/// 已掉券的日子里，再掉一张**不同的**券的概率 = 10%（玄参 B13.5）。
///
/// 🔴 **Guard-B13.11 起本常量的落点变了**：10% 不再是「掉落阶段的付费普惠
/// 加成」，而是「**高级宝箱内**的奖池」—— 实际生效常量是
/// [kGuardChestBonusChance]，B13.20 起全局出现率 = 30% 高级宝箱 × 20% = **6%/天**。
/// 本常量保留只为「旧口令的对照读数」，任何新代码**不得**用它做判据。
const double kGuardDropDualChance = 0.10;

// ── 券的生效上限（🔴 防「一键批量 + 称号」放大，不得删）───────────────────
//
// 🔴 B13.4（玄参 2026-11-11）：浇水券 / 劳动券已改「当日不限次」——原
// kGuardWaterVoucherMaxSaves=6 / kGuardLaborVoucherCap=4 两条**减免钳制废除**
// （真机实测：浇 6 次后价格从 4 跳回 5，即旧封顶用尽）。两个常量**保留**，
// 只作存量存档 buff 记账的兼容字段（见 GuardVoucherKind.isUnlimitedDaily），
// 任何新代码不得再用它们钳制减免。施肥券按次、免费券单株单次的口径不变。

/// 浇水券每次浇水每盆减免。单位：☀。
const int kGuardWaterVoucherSave = 1;

/// 🔴【已退役】浇水券旧版当日节省上限（仅作存量存档记账兼容，不钳制减免）。
/// 单位：☀/天。B13.4 起浇水券当日不限次。
const int kGuardWaterVoucherMaxSaves = 6;

/// 施肥券减免额（今日**每次**施肥都 −2 ☀）。单位：☀。
const int kGuardFertilizerVoucherSave = 2;

/// 施肥券当日可用次数上界 = 最大盆位数（每盆每天限施 1 次，见
/// [kPlantFertilizeMaxPerDay]）⇒ 一天最多 12 次、净省最多 24 ☀。
/// 语义是「今日每次施肥都 −2」，不是「首次」；本常量只是账本的记账上界，
/// 真实游戏里 4 盆（默认容量）只会用到 4 次。
const int kGuardFertilizerVoucherQuota = kGardenPotCapacityMax;

/// 劳动券每次清理追加阳光。单位：☀/次。
const int kGuardLaborVoucherBonus = 1;

/// 🔴【已退役】劳动券旧版当日追加上限（仅作存量存档记账兼容，不钳制减免）。
/// 单位：☀/天。B13.4 起劳动券当日不限次。
const int kGuardLaborVoucherCap = 4;

// ── 掉落面值（经济测算与结算卡显示的唯一来源）───────────────────────────
//
// 口径：面值 = 「这张券在正常情况下能省多少 ☀」，**不是**发放的实际金额。
// PRD §5.1 的 E[D] = 3.525 由本段的 min/max 中点乘以概率得出（单测钉死）。

/// 浇水券面值下限。单位：☀。典型 5 盆 × 1☀ = 5（PRD §3.7 表「5~6」）。
const double kGuardFaceValueWaterVoucherMin = 5;

/// 浇水券面值上限。单位：☀。
///
/// 🔴 B13.4 起浇水券当日不限次，本值只是**典型面值口径**（沿用旧 6 ☀ 数字，
/// 供经济测算 E[D] 单测继续成立）；不再是生效上限。
/// （`1.0 *` 是为了把 int 常量提成 double 常量 —— `const double x = intConst`
/// 在 Dart 里不合法，`.toDouble()` 也不是常量表达式。）
const double kGuardFaceValueWaterVoucherMax = 1.0 * kGuardWaterVoucherMaxSaves;

/// 劳动券面值下限。单位：☀。典型 2 次清理 × 1☀ = 2（PRD §3.7 表「2~3」）。
const double kGuardFaceValueLaborVoucherMin = 2;

/// 劳动券面值上限。单位：☀。🔴 B13.4 起劳动券当日不限次，本值只是「典型面值」
/// 口径（旧封顶 [kGuardLaborVoucherCap]=4 已退役）。
const double kGuardFaceValueLaborVoucherMax = 3;

/// 施肥券面值（**单次**减免额；结算卡 perk 读不到时的回退口径）。单位：☀。
/// 当日最多可用 [kGuardFertilizerVoucherQuota] 次，但面值仍指一次施肥的减免。
const double kGuardFaceValueFertilizerVoucher = 1.0 * kGuardFertilizerVoucherSave;

/// 免费浇水券面值。单位：☀。= 一盆一次浇水的标价（称号减免前）。
const double kGuardFaceValueFreeWater = 1.0 * kPlantWaterCost;

/// 免费施肥券面值。单位：☀。= 一盆一次施肥的标价（称号减免前）。
const double kGuardFaceValueFreeFertilize = 1.0 * kPlantFertilizeCost;

/// 免费浇水 ×3 券面值（B13.19）。单位：☀。= 3 盆各免一次浇水（3 × 一盆标价）。
const double kGuardFaceValueFreeWater3 = 3.0 * kPlantWaterCost;

/// 免费施肥 ×2 券面值（B13.19）。单位：☀。= 2 盆各免一次施肥（2 × 一盆标价）。
const double kGuardFaceValueFreeFertilize2 = 2.0 * kPlantFertilizeCost;

/// 专注加餐券面值（B13.20 新增）。单位：☀。= 达成「当日累计专注 ≥
/// [kGuardFocusMealThresholdMin] 分钟」后一次性到账的固定阳光
/// [kGuardFocusMealSun]（面值 = 实发，恒定值）。
const double kGuardFaceValueFocusMeal = 1.0 * kGuardFocusMealSun;

/// 专注放大券面值下限（B13.20 新增）。单位：☀。
///
/// 估算口径：典型单场专注 20~30 分钟 ⇒ +20% ≈ 4~6 ☀/场，一日两场取 8。
const double kGuardFaceValueFocusBoostMin = 8;

/// 专注放大券面值上限（B13.20 新增）。单位：☀。典型两场合计 +20% 上探 12。
const double kGuardFaceValueFocusBoostMax = 12;

/// 无道具档面值。单位：☀。（档位存在但面值为 0，保底阳光另计）
const double kGuardFaceValueNothing = 0;

// ── 专注加成券（B13.20 新增：专注结算接线）───────────────────────────────
//
// 玄参 2026-11-13 拍板：新增两种**被动**券，掉落进守卫券库、在**专注结算**
// 时生效（不走养护减免链路）：
//  · 专注加餐券：当日累计专注 ≥ [kGuardFocusMealThresholdMin] 分钟 ⇒ 额外
//    +[kGuardFocusMealSun] ☀（一次性，达成瞬间自动到账 + 浮字提示）；
//  · 专注放大券：当日每场专注结算阳光 +[kGuardFocusBoostRate]（乘算）。
//
// 🔴 加成阳光**不占**每日专注上限：走独立 refType
// [kGuardFocusBonusRefType]（额度只按 `focus_session` 聚合，天然不挤占，
// 与「成长奖励不算在内」同一条口径，玄参对齐点④确认）。

/// 专注加餐券的达成门槛。单位：分钟（当日**累计**实际专注）。
const double kGuardFocusMealThresholdMin = 15;

/// 专注加餐券的到账金额。单位：☀。
const double kGuardFocusMealSun = 10;

/// 专注放大券的加成比例（乘算在本场专注阳光上）。
const double kGuardFocusBoostRate = 0.20;

/// 专注券加成的账本 refType（**独立于** `focus_session` ⇒ 不占每日专注上限）。
const String kGuardFocusBonusRefType = 'guard_focus_bonus';

// ── 战斗（P0 = 占位 emoji demo）──────────────────────────────────────────

/// 战斗总时长。单位：ms。玄参要求 ~10 秒（不是 3 秒）。
///
/// 🔴 这是本玩法**唯一**的屏幕占用，不得上调（会破坏「不盯屏」原则）。
const int kGuardBattleMs = 10000;

/// 战斗结束 → 结算卡的过渡时长。单位：ms。
///
/// ⚠️ 历史名保留（原义「跳过后直接落到结算卡」）：**宝箱批次起战斗已不可跳过**
/// （`kGuardBattleSkipDelayMs` 与本批次一并删除），本常量只剩「结算卡路由入场
/// 过渡」这一个含义，值不变（200ms）以免旧路径观感变化。
const int kGuardBattleToResultMs = 200;

// ── 账本 refType（🔴 字符串一经写入即冻结；须同步补 refLabelOf）──────────
//
// 类型（SunlightType）复既有枚举值，**不新增枚举值**：
//   · 收入两条走 `SunlightType.earn`；
//   · 支出两条走 `SunlightType.plant`（与种植/养护同源，可追溯）。

/// 付费赶走（支出）。
const String kGuardPayRefType = 'guard_pay';

/// 赶走的必得阳光（收入）。
const String kGuardWinRefType = 'guard_win';

/// 未处理被偷的阳光（支出）。
const String kGuardStolenRefType = 'guard_stolen';

/// 账本 refId（按园记账，不按株）。冻结。
const String kGuardRefId = 'garden';

/// 🔴 B13.27 增量（C120-13，2026-11-16 玄参拍板「惩罚必达」）：**未开火场固定
/// 惩罚**行的账本 refId —— 与开火场的 [kGuardRefId]（'garden'）**刻意分流**：
/// 开火场 `recordBattleTheft` 的同日互斥判据按 refId='garden' 计数，惩罚行若
/// 也用 'garden' 会误伤同日开火场的偷窃落账（反之亦然）。refType 仍统一
/// [kGuardStolenRefType]（报表口径「被偷」不变）；行主键 id 另带 `_p<序号>`
/// 后缀（序号 = 当日惩罚行数），同日多场调试连打各行独立、重放被主键去重吞掉。
const String kGuardNoFirePenaltyRefId = 'garden_penalty';

/// 读「今日券」的**有界超时**（花园页 / 养护卡）。
///
/// 与 `kGuardTodayReadTimeout`（`guard_today_state.dart`，600ms）同量级：
/// 券链是 1 次 prefs 读，600ms 只为兜住冷启动抖动。
/// 超时 / 异常 ⇒ 页面视同「今天没有券」（价格原样），**绝不阻塞花园页**：
/// 守卫状态在未 override `sharedPreferencesProvider` 的 widget 宿主里会直接
/// `UnimplementedError`，裸 await 会把它打成整页错误页。
const Duration kGuardVoucherReadTimeout = Duration(milliseconds: 600);

// ── 存储键 ───────────────────────────────────────────────────────────────

/// 当日状态 JSON 的 prefs 键**前缀**（实际键 = 前缀 + childId）。
///
/// 🔴 必须带 childId 后缀：`SharedPreferences` 是**设备级**，而专注/植物数据是
/// childId 级；不带后缀会让「A 的小偷出现在 B 的今日页」。
const String kGuardDayStatePrefPrefix = 'guard_day_state_v2_';

/// 持久守卫能量余额的 prefs 键前缀（实际键 = 前缀 + childId）。
///
/// 🔴 与 [kGuardDayStatePrefPrefix] **刻意分离**：跨天结算 `expire()` 会
/// clear 当日状态键；能量是「只能消耗、不能随天数消失」的余额，
/// 不能挂在会被清掉的键上（玄参 v0.3 验收反馈 3）。
const String kGuardEnergyPrefPrefix = 'guard_energy_v1_';

// ── 向日葵守卫 · 大招能量（增量，仅追加不改既有值）─────────────────────────

/// 大招能量 prefs 键前缀（实际状态键 = 前缀 + childId；去重键 =
/// 前缀 + `credited_` + childId）。
///
/// 🔴 与 [kGuardEnergyPrefPrefix] **物理隔离**：两套能量完全并存、互不读写
/// （口径 1 / C3 / 架构 §8-S1）。同为设备级 prefs + childId 后缀策略（B5）。
const String kGuardUltimatePrefPrefix = 'guard_ultimate_v1_';

/// 攒满 1 格大招能量所需的累计在场专注分钟（架构 §1.2）。
const int kMinPerUltimateCell = 30;

/// 大招能量格数上限（架构 §1.2；满 2 格零头强制归 0）。
const int kMaxUltimateCells = 2;

/// 头顶大招能量条顶边相对战士 [GuardCardLayout.soldierRect.top] 的上移间距
/// （× 卡片 e），保证能量条悬在战士头顶、不与战士重叠（架构 §8-S8）。
const double kUltimateBarAboveGap = 5.0;

/// 头顶大招能量条单格宽（× e）。
const double kUltimateBarCellWidth = 20.0;

/// 头顶大招能量条高（× e）。
const double kUltimateBarCellHeight = 6.0;

/// 头顶大招能量条两格间隙（× e）。
const double kUltimateBarGap = 3.0;

/// 大招特效无 walking 怪时的回退横向偏移（加在 `channelLeft` 上，× e；
/// 落在横向通道内，绝不落在战士脚下；架构 §8-S8）。
const double kUltimateFxFallbackDx = 24.0;

/// 大招**单段**演出时长（ms）= 该段音轨时长（cast / fx 各约 4s）。
///
/// 两段各用本常量作帧序列时长，音轨与帧同起点启动。
/// 🔴 2026-11-24 真机反馈 4（8s → 6s）：cast 仍播满 4000ms，fx 段在 cast
/// 起播 [kUltimateFxCastLeadMs] 后提前上树（两段重叠 2s，总演出 6s）；
/// fx 音轨走叠加池，不掐断仍未播完的 cast 音轨。
const int kUltimateFxDurationMs = 4000;

/// 大招 cast 段起播后，**提前挂 fx 段**的提前量（ms）。
///
/// 🔴 2026-11-24 真机反馈 4：旧「cast 4s + fx 4s = 8s」太长；改为 cast
/// 第 2 秒就让 fx 上树，总演出 = 4000 + (4000 − 2000) = **6000ms**。
/// 仅驱动表现层挂 fx widget（+ 发一次 castDone 通知），**不喂 sim**：
/// `castUltimate` 仍点击后下一帧立即执行，战果逐位不变。
const int kUltimateFxCastLeadMs = 2000;

/// 大招**释放动作帧**目录（🔴 C129 玄参拍板：中英**统一一套帧**，语言无关；
/// 战士本体原位播 27 帧；与 fx 段分离）。
///
/// 🔴 C130（玄参「你不要给我切割」）：源「统一大招动画帧」720² **不裁切**，
/// 保留原始全画布导出（光效帧 012..026 铺满画布，任何裁窗都会把光效切出硬边）。
/// 「战士与待机大小一致」由**绘制框按实体占比补偿**实现（见
/// [kGuardCastFramePx] / `guard_card_layout.ultimateCastPaintHeight`）。亮度按
/// 战士实体帧子集对齐待机 luma（156.77）。增益随素材重校准：旧「统一大招动画帧」
/// 原 luma 144.49 → 1.1027；2026-11-22 新「大招动作优化」原 luma 149.39 →
/// 1.0586（见 `tools/convert_guard_ultimate_assets.py`）。语言区别只在 cast
/// 音效（`kUltimateFxCastSfxZh` 保留）。
const String kUltimateFxCastDir = 'assets/guard/soldier_ultimate';

/// 大招动作帧数（统一版源 27 帧，🔴 C130 起保留原始 720² 全画布）。
const int kUltimateFxCastFrames = 27;

/// 统一大招帧**画布边长**（像素）。🔴 C130：素材一概不裁切（玄参
/// 「你不要给我切割」），导入导出均为 720² 全画布；绘制框按本值与
/// [kGuardCastAnchorFrameHeightPx] 反解（`720/238 ≈ 3.025` 倍补偿）。
const double kGuardCastFramePx = 720;

/// **锚点基准帧**（🔴 C131 = frame006，蓄力主体张态）的实体（alpha>128）
/// 包围盒**高**（像素；管线实测 238，bbox = (216,216,464,454)）。
///
/// 🔴 C131（玄参复验否决 C130「向日葵释放大招时还是变小了」）：统一素材是
/// 「蓄力→爆发→收尾」动作，战士实体每帧变化极大（frame001 148px → frame009
/// 255px → 光效帧铺满）。C130 以**并集最大张态**（frame009，255px）为基准 ⇒
/// 蓄力帧 001..008 渲染只有 35~59pt，玄参按下大招立即看到「小战士」。补偿
/// 基准改为**蓄力主体帧 frame006（238px）**：按下大招的主体段（frame005..008）
/// 渲染 ≈ 待机同大（58~63pt），爆发峰值 frame009 比待机大 ~7%（动作爆发感，
/// 玄参「大小一致」观感口径下可接受）。绘制框补偿公式：
/// `castPaintHeight = 待机绘制高 × [kGuardCastFramePx] / 本值`，使**锚点帧**
/// 实体渲染高逐位等于待机（待机实体并集 = 全画布 362×372）。换素材必须跑
/// 管线重测并同步本值。
const double kGuardCastAnchorFrameHeightPx = 238;

/// 锚点基准帧（frame006）实体包围盒**底边**（画布 y 坐标；实测 454，即
/// bbox 下边界，像素 [216..453] 的开区间端点）。cast 画布经 OverflowBox
/// 居中后再平移「让锚点帧底边踩 soldierRect 底边（基线）」的位移 ——
/// 战士站地面、不漂浮不下沉（C131 锚点从「实体中心配准」改为此口径）。
const double kGuardCastAnchorFrameBottomPx = 454;

/// 锚点基准帧（frame006）实体包围盒**中心 x**（画布坐标；实测 340.0，
/// 非画布几何中心 360）。x 仍按「锚点帧实体中心对齐 soldierRect 中心 x」
/// 配准（纵向锚点已由底边接管，见 [kGuardCastAnchorFrameBottomPx]）。
const double kGuardCastAnchorFrameCenterXPx = 340;

/// 🔴 C132 大招 cast 段**视觉调优旋钮**（玄参 2026-11-23 拍板：放弃精确计算
/// 路线，「你要是计算不清楚，就先放大，然后我再视觉上配合你调试」）。
///
/// 依据：主理人目测两张真机截图（大招中 vs 待机）——待机战士约占守卫卡高
/// 8 成、大招战士约一半出头，比值 ≈ 1.8；🔴 玄参真机初调反馈 1.8 偏大，
/// 回调 **1.5**（2026-11-21）。本系数乘在 C131 几何基准
/// （`soldierRect.height × 720 / [kGuardCastAnchorFrameHeightPx]`）之上：
/// `castPaintHeight = soldierRect.height × 720/238 × 本值`（390 档
/// 181.51 × 1.5 ≈ **272.27**）。
///
/// 🔴 视觉调优旋钮 —— 玄参配合真机调试用，「再大点 / 小点」**只改此值**；
/// 锚点恒等式（frame006 底边踩基线、实体中心 x 对齐槽位中心）对本值
/// **代数不变**（dy/dx 公式里的绘制高项随系数自动成立，见
/// `guard_card_layout.ultimateCastAlignOffset`），测试期望按
/// `× 本值` 重算（`guard_cast_size_alignment_test.dart`）。后续多轮微调时
/// 改动面收敛在「1 常量 + 测试期望」。非 cast 姿态（idle/attack）与 fx
/// 特效层零触碰 —— 本系数只作用于 cast 段绘制框。
const double kGuardCastVisualScale = 1.5;

/// C132-b（玄参真机初调第 2 项）：大招人物**水平位置**视觉微调旋钮。单位 pt，
/// 正 = 右移 / 负 = 左移。
///
/// 依据：玄参真机反馈「放大招的位置比待机偏右」。理论接线正确（锚点帧
/// frame006 的实体 bbox 中心 x=340/720 对齐槽位中心 x），但 bbox 含权杖、
/// 盾牌等**非对称元素** ⇒ bbox 中心 ≠ 人物视觉中心，且释放动作帧间人物
/// 本身左右摆动（实测各帧实体中心 x ≈ 340~369）。初值 −6pt，玄参三轮复验
/// （「再往左 5pt」→「改到 −12」→「改为 −13」）⇒ **−13pt**（2026-11-21）。
/// 「偏左/偏右」只改此值。
const double kGuardCastVisualOffsetX = -13.0;

/// C132-e（玄参真机初调第 3 项）：大招人物**纵向位置**视觉微调旋钮。单位 pt，
/// 正 = 下移 / 负 = 上移。
///
/// 依据：玄参真机反馈「上下的位置，还需要再往下放一些，大概往下移动 4pt」
/// 初值 +4pt，玄参复验再调 ⇒ **+6pt**（2026-11-21）。
/// 注意这会**有意偏离** C131「底边踩基线」几何恒等式（人物基线观感与素材
/// bbox 底边的偏差由视觉拍板）。
const double kGuardCastVisualOffsetY = 6.0;

/// cast 段音轨（英文 / 中文；fx 音轨中英通用，见 `guard_ultimate_fx.dart`）。
const String kUltimateFxCastSfx = 'assets/audio/sfx/guard_ultimate_cast.mp3';
const String kUltimateFxCastSfxZh =
    'assets/audio/sfx/guard_ultimate_cast_zh.mp3';

/// 大招特效帧的**视觉重心纵向位置**（占绘制盒高的比例）。
///
/// 🔴 玄参 2026-11-21「技能特效有点靠下，没看清」：fx 素材 1470×630 的 alpha
/// 加权视觉重心在帧高 68%~79%（不是几何中心 50%），旧 `top = anchor.dy - h/2`
/// 把几何中心放在怪物中心 ⇒ 视觉重心落在卡底。改为
/// `top = anchor.dy - kUltimateFxVisualCenterY * h`。
/// 🔴 2026-11-24 真机反馈「打在半空没落地」：新素材的视觉爆发重心更靠下，
/// 本值 0.68 → **0.52**（特效整体下移 ~0.16h ≈ 18pt，更贴怪物站位）。
/// 刻意仍 > 0.5，保持 `box.top < anchor.dy - 0.5h` 的「高于几何中心」方向不变。
/// X / 宽 / 高 / uiScale 一律不动。
const double kUltimateFxVisualCenterY = 0.52;

/// 大招**特效**帧目录（怪物聚集区 1470×630 纯特效，不含战士形象）。
const String kUltimateFxEffectDir = 'assets/guard/ultimate_fx';

/// 大招特效帧数（源 `大招特效/frame001..027.png`，1470×630）。
const int kUltimateFxEffectFrames = 27;

/// 大招能量条 / 🔒 的语义标签 i18n key（P1-02；领域层零 CJK）。
const String kUltimateEnergySemanticsKey = 'guard_ultimate_energy_semantics';
const String kUltimateLockSemanticsKey = 'guard_ultimate_lock_semantics';

/// 免费档点战士 / 能量为 0 时的 i18n 提示 key（B2 / C62）。
const String kUltimateEmptyHintKey = 'guard_ultimate_empty_hint';

/// 「守卫战教学浮层已看过」的 prefs 键（B7：教学从「每天一次」改为**永久一次**）。
///
/// 🔴 为什么不再用 `GuardDayState.tutorialSeen`：那个字段活在**当日存档**里，
/// 跨天由 `resolve()` 生成新存档时回到 false ⇒ 玄参真机「每天都要再看一遍教学」。
/// 教学讲的是「这游戏怎么玩」，是一辈子一次的知识 ⇒ 落在**设备级 prefs** 上，
/// 与日期 / 存档生命周期彻底解耦。
///
/// ⚠️ 没有 childId 后缀：教学是**设备**级知识（同一台设备上换个孩子不需要重讲）。
/// 字段 `GuardDayState.tutorialSeen` 保留（老存档向后兼容），但**不再驱动弹层**。
const String kGuardTutorialSeenPrefKey = 'guard_tutorial_seen_v1';

/// 「首株植物守卫说明卡」已看过（B13.15，设备级 prefs，**一辈子一次**）。
///
/// 玄参 2026-11-12 第 5 条：种下第一个植物后回到今日首页，弹一张守卫玩法
/// 简介卡（「花园有了新植物，会有小动物来偷，别担心，向日葵战士会帮你守护」）。
/// 判据 = 花园里有存活植物 && 本键未置 ⇒ 弹卡并置位；与
/// [kGuardTutorialSeenPrefKey] 同一 prefs 宿主（`DataManagementService.clearAll`
/// 会一并清掉，可接受）。⚠️ 无 childId 后缀：守护概念是设备级知识。
const String kGuardFirstPlantIntroSeenPrefKey =
    'guard_first_plant_intro_seen_v1';

/// 「阳光胶囊点击教学」已讲过的**场次计数** prefs 键（玄参 2026-11-16 拍板）。
///
/// 玄参原话：「孩子并不了解阳光胶囊是哪个，需要在前3次战斗的时候对阳光胶囊的
/// 位置进行提醒，提醒孩子点击帮助向日葵攻击」。口径：每次守卫战**结算时** +1
/// （挂点 = 今日页 `_onBattleFinished`，一场恰好记一次）；读取 < [kGuardPillTeachMaxBattles]
/// ⇒ 该场战斗态显示引导气泡；孩子首次点击胶囊即消失（本场不再现）。
///
/// ⚠️ 无 childId 后缀：教学是**设备级**知识（与 [kGuardTutorialSeenPrefKey] 同一
/// prefs 宿主，`DataManagementService.clearAll` 会一并清掉，可接受）。
const String kGuardPillTeachCountPrefKey = 'guard_pill_teach_count_v1';

/// 阳光胶囊点击教学的**提醒场数上限**：计数 < 本值 ⇒ 该场显示引导气泡（前 3 场）。
const int kGuardPillTeachMaxBattles = 3;

// ── 埋点事件名（复用 `TrackingRepository.track`，`TrackingType.metric`）──

/// 小偷生成。
const String kGuardTrackSpawn = 'guard_spawn';

/// 成本判定（free / paid / short）。
const String kGuardTrackResolve = 'guard_resolve';

/// 领取。
const String kGuardTrackClaim = 'guard_claim';

/// 未处理被偷。
const String kGuardTrackStolen = 'guard_stolen';

/// 🔴 券核销（算 η 的唯一依据）。
const String kGuardTrackVoucherUsed = 'guard_voucher_used';

// ⚠️ 宝箱批次（Guard-B13.11）已删除 `kGuardTrackSkip`（'guard_battle_skip'）：
//    「跳过战斗」入口随宝箱演出一起退役（宝箱阶段 + 开箱 + 结算卡全程不可跳过），
//    埋点名与 ARB 文案 `guard_battle_skip` 同批清理 —— 留一个永远不上报的
//    埋点名只会让后来人以为「曾经埋过、现在大概是漏埋了」。

// ── UI 几何（今日页胶囊，PRD §8.1）────────────────────────────────────────

/// 胶囊高度。单位：pt。= 44 触控下限，且比 64pt 状态卡矮 ⇒ 视觉上是「提示条」。
const double kGuardPillHeight = 44;

/// 胶囊与下方第一张状态卡的间距。单位：pt。
const double kGuardPillGap = 10;

/// 胶囊圆角半径。单位：pt（= 高度一半 ⇒ 真胶囊形）。
const double kGuardPillRadius = 22;

// ── 守卫战 v2（卡片内 30s 手动守卫战）────────────────────────────────────
//
// 真源：`docs/花园守卫_守卫战玩法_增量设计_v1.md` §4.2 参数表。
// 🔴 每一项都是「设计文档 §4 建议值，PRD 标注为玄参可调参项」：调参只改这里的
// 数字、不改结构（`guard_battle_sim.dart` / `guard_service.dart` 零 diff）。
// 🔴 本段为**纯追加**：不改上方任何既有常量；`kGuardBattleSalt` 是与
// [kGuardDaySaltV2] 平行的新盐，只新增不改旧盐 ⇒ `deriveGuardRoll` 的五个
// 冻结通道零扰动。

/// 战斗窗口时长。单位：ms。从第一只怪入场（t=0）计时；到点剩余怪撤退，
/// 已执行的偷窃不回滚（设计文档 §4.3 待确认⑤ 推荐项）。
const int kGuardBattleWindowMs = 30000;

/// 出怪时刻表。单位：ms。怪数取前 N 项（N ∈ [kGuardMonsterCountMin,
/// kGuardMonsterCountMax]），第 0 只 t=0 入场，间隔 2.5s。
///
/// 🔴 B13.22（玄参 2026-11-14 第二轮拍板）：怪数改 **8~12 只**后表长 5 → 12、
/// 间隔 6s → 2.5s —— 12 只 × 2.5s = 末怪 27.5s 进场，仍落在 30s 战斗窗口内
/// （6s 间隔下第 7 只起就会在窗口外出场，永远打不到）。怪横穿卡片 ~19~25s
/// （速度 13~17pt/s），2.5s 间隔 ⇒ 同屏怪峰值 ~8 只（原 5 只）——玄参明确
/// 「3~5 只都嫌少」，拥挤是本参数的预期效果。
const List<int> kGuardSpawnOffsetsMs = <int>[
  0, 2500, 5000, 7500, 10000, 12500,
  15000, 17500, 20000, 22500, 25000, 27500,
];

/// 战士攻击静态的切换时长。单位：ms（B5b 素材接线：开火瞬间切攻击图，
/// 到点回待机循环帧；纯演出时长，不进 sim 时间轴、不影响确定性）。
const int kGuardSoldierAttackFlashMs = 300;

/// 守卫序列帧的单帧时长。单位：ms（B5b：待机 19 帧 ≈ 1.9s/圈、m1 7 帧
/// 0.7s/圈；帧数由 AssetManifest 实测 ⇒ 换帧数不改本常量）。
const int kGuardAnimFrameMs = 100;

/// 战士**受击**姿态的持续时长。单位：ms（玄参 2026-11-16：「怪物在接触到
/// 向日葵战士的时候，需要有反馈……向日葵受击后要有闪烁效果」—— 素材
/// `soldier_hit.png` 静态单帧 + 闪烁，800ms 后回站立）。
///
/// 与攻击帧 [kGuardSoldierAttackFlashMs] 同口径：**纯演出时长**，由战斗层
/// `theft` 事件触发（怪到门 = 贴住战士，每怪恰好一次），不进 sim 时间轴、
/// 不影响确定性。攻击姿态进行中若同时受击，**受击优先**。
const int kGuardSoldierHitFlashMs = 800;

/// 战士受击在 [kGuardSoldierHitFlashMs] 内完成的**闪烁次数**（玄参：受击后
/// 「闪烁」，800ms 内明暗 2 个整周期）。
const int kGuardSoldierHitFlashPulses = 2;

/// 战士受击闪烁的**闪烁深度**：本体不透明度最低压到 `1 − 本值`（0.45）。
/// 与怪的受击闪动 [kGuardHitFlashDepth] 同实现思路（Opacity 明暗，不用色块）。
const double kGuardSoldierHitFlashDepth = 0.55;

/// 「MISS」打击反馈的存活时长。单位：ms（B8：玄参「闪避没表现」）。
///
/// 上浮 + 淡出共用这一条时长：`t ∈ [0,1]` 期间 y 上浮 18pt、opacity 1 → 0。
/// 纯演出，**不进 sim 时间轴**（由战斗层自己的 ticker 驱动）⇒ 不影响确定性。
const int kGuardMissFxMs = 600;

/// 击杀掉落的「阳光精灵」VFX 存活时长。单位：ms（B13.8 玄参提案拍板）。
///
/// 上飞 + 漂移 + 淡出共用这一条时长：`t ∈ [0,1]` 期间 y **上飞**、x 随机漂移、
/// opacity 先亮着飞再加速淡出（见 [kGuardSunRisePt]）。🔴 **纯渲染层**：
/// 随机数只允许出现在战斗 Fx 层（`math.Random()`），绝不进 sim / 领域层 ——
/// 确定性零破口。
const int kGuardSunDropFxMs = 700;

/// 阳光精灵**上飞**的纵向行程。单位：pt（Guard-B13.11 玄参裁定：原「下落」改「上飞」）。
///
/// 🔴 为什么是 26 而不是更大：怪的水平带被 `mapMonsterY` 钳在场景卡**底部**的
/// 倒计时细线之上，卡高只有 [kGuardSceneCardHeight] = 112pt —— 上飞超过 ~30pt
/// 就会碰到卡顶的计时条 / 能量点（玄参明确「不许盖住顶部 UI」）。
/// 真机若视觉压到房子，只调本常量（22 / 20），其余代码零改动。
const double kGuardSunRisePt = 26;

/// 阳光精灵上飞时「开始淡出」的行程比例（前 60% 亮着飞，后 40% 加速淡出）。
///
/// 玄参口径：「先看到它飞起来，再淡掉」—— 一冒头就消失等于没演出。
const double kGuardSunRiseFadeStart = 0.60;

/// 阳光精灵淡出起点的不透明度（到 [kGuardSunRiseFadeStart] 时衰减到这个值）。
const double kGuardSunRiseFadeStartOpacity = 0.35;

/// 怪物受击「闪动」反馈的存活时长。单位：ms（B13.20b 玄参 2026-11-13：
/// 「子弹打到小怪物后……给小怪物也做一个闪动的效果」）。
///
/// 与 MISS / 阳光精灵同口径：**纯渲染层演出**，由战斗层 ticker 用事件 `tMs`
/// 推导，不进 sim 时间轴、不影响确定性。180ms 内完成 3 次明暗（[kGuardHitFlashPulses]）。
const int kGuardHitFlashMs = 180;

/// 受击闪动的**闪烁深度**：怪本体不透明度最低压到 `1 − 0.75 = 0.25`。
///
/// 闪动实现 = 怪本体 `Opacity` 来回明暗（对透明背景 webp 帧最自然）；
/// 不用白色色块盖上去（会把怪框出一块白色矩形痕迹）。
const double kGuardHitFlashDepth = 0.75;

/// 受击闪动在 [kGuardHitFlashMs] 内完成的**明暗往返次数**。
const int kGuardHitFlashPulses = 3;

/// 受击**击退**的时长（B13.20d，玄参 2026-11-13：「怪物被命中后，音效、闪烁、
/// 被击退一小段距离」）。与闪动共用同一个受击时刻账本（hit / kill 的 `tMs`）——
/// 再次被击中则从头重弹，与闪烁刷新同源。
///
/// 与闪动同口径：**纯渲染层演出**（卡片空间向右的位移，远离战士方向），
/// 不进 sim 时间轴、不影响确定性；击灭（kill）瞬间不击退——怪转入逃跑演出。
const int kGuardKnockbackMs = 180;

/// 受击击退的**峰值位移**（卡片空间 pt，× uiScale 等比放大）。
///
/// 曲线 = `sin(π·t)` 平滑往返（前半冲出、后半回位），由
/// `GuardBattleField.knockbackOffsetAt` 归一化到 [0,1]，渲染层乘本值。
const double kGuardKnockbackPt = 10.0;

/// 子弹**拖尾**的圆点数（B13.20b 玄参：「发射的子弹也做一个拖尾的效果」）。
///
/// 纯渲染层：拖尾 = 子弹沿运动反方向排布的渐小渐淡圆点，方向由战斗层
/// 帧间差分推导（sim 快照不带速度，**sim 一个字节不动**）。
const int kGuardBulletTrailDots = 3;

/// 拖尾圆点相对子弹的**尺寸比例表**（index 0 = 最贴子弹；与
/// [kGuardBulletTrailDots] 等长，越远越小）。
const List<double> kGuardBulletTrailDotScales = <double>[0.72, 0.52, 0.36];

/// 拖尾圆点的**不透明度表**（index 0 = 最贴子弹；越远越淡）。
const List<double> kGuardBulletTrailDotOpacities = <double>[0.50, 0.32, 0.18];

/// 拖尾相邻圆点中心的间距（= 子弹渲染边长的倍数；随 uiScale 自然缩放）。
const double kGuardBulletTrailGapFactor = 0.9;

/// 怪物数量下限。通道 `count` 落桶。
///
/// 🔴 B13.22（玄参 2026-11-14 第二轮拍板）：B13.21 的「1~3 只」是玄参对指令的
/// 复述纠偏（原意 = **种类** 1~3 种）；数量口径为 **8~12 只**。同日同孩由
/// `count` 通道确定落桶（`_intInRange` 闭区间 [8,12]），历史 seed 的怪数重掷
/// 属预期内（战局剧本本来就按天重掷，不存在跨天兼容问题）。
///
/// 🔴 B13.27（玄参 2026-11-16 模拟器验收）：8~12 偏多，改 **6~9**（闭区间
/// [6,9]）；出怪表 12 项 @2.5s 不动（6~9 ≤ 12 恒有定义）。
const int kGuardMonsterCountMin = 6;

/// 怪物数量上限（B13.22：3 → 12；B13.27：12 → 9，见 [kGuardMonsterCountMin]）。
///
/// ⚠️ [kGuardSpawnOffsetsMs] 表长 12（间隔 2.5s），N ≤ 9 ≤ 12 恒有定义。
const int kGuardMonsterCountMax = 9;

/// 怪物**入场滑入**的总时长。单位：ms（玄参 2026-11-16 拍板，见
/// [kGuardMonsterEntrySlidePt]）。400ms 后偏移恒为 0 ⇒ 渲染与滑入前逐字节一致。
const int kGuardMonsterEntrySlideMs = 400;

/// 怪物出生位置的**入场滑入位移**（卡片空间 pt，390 卡基准）。
///
/// 🔴 **B13.26（玄参 2026-11-16：「怪物出现的位置有点太靠左……需要往右移动
/// 一些」）**：怪出生在卡内 `channelRight`（390 卡 ≈ 314pt = 卡宽 80.5%），
/// 与右侧红旗/开始钮区域不对齐。修法 = **纯渲染层入场滑入**：怪出场后前
/// [kGuardMonsterEntrySlideMs] 内渲染 x 额外偏移 `+Δ × (1 − elapsed/400)`
/// （向右为正，Δ 随场景缩放 `GuardCardLayout.e` 等比缩放 —— 与怪 extent
/// 同一把尺），400ms 后为 0。**sim 一个字节不动**（行程/到门判定/确定性红线）。
///
/// ## 🔴 Δ = 36 的 z 序裁决（实现时实测确认）
/// 场景卡 Stack 的绘制顺序 = … L4 战斗层（`GuardBattleField`，:316）→ 右簇
/// （`rightClusterRect`，:354）—— **怪画在右簇之下**，滑入时从券卡/旗标
/// **后面**探出，不会遮挡右簇 ⇒ 按需求口径保持 **36**（若怪画在右簇之上
/// 会遮挡券卡，才需降为 24）。战斗态右簇槽位本身留空（`SizedBox.shrink`），
/// 视觉上不产生遮挡。
///
/// ## clip 复核
/// 滑入期间怪右缘最远 = `channelRight + Δ + 半个 m3`：390 卡 ≈ 380.5 < 390、
/// 320 窄卡（×0.85）≈ 311.9 < 320 ⇒ 不越出整卡 clipRect（战斗层 `Stack`
/// 的 `Clip.hardEdge` 边界 = 整张卡）；iPad 宽卡越出部分 = 屏幕边缘外的
/// 「从画外滑入」，被裁属预期演出，**无需放宽 clip 区**。
const double kGuardMonsterEntrySlidePt = 36.0;

/// 每天出场的**怪物种类数**下限（B13.22 新增，日级通道 `kind_n` 落桶）。
///
/// 玄参 2026-11-14 第二轮拍板：「每次出现怪物的**种类** 1~3 种」——当天先掷
/// 种类数 k ∈ [1,3]，再从 3 种怪里确定性地选 k 种组成当日种类池，8~12 只怪
/// 逐只从池内落桶。同日同孩确定，跨天随机。
const int kGuardMonsterKindCountMin = 1;

/// 每天出场的怪物种类数上限（见 [kGuardMonsterKindCountMin]）。
///
/// 上限 = 3 = 三种怪（m1 馋光鼠 / m2 食叶虫 / m3 贪婪鼬）全部在场。
const int kGuardMonsterKindCountMax = 3;

/// m1（棕怪）行走速度。单位：pt/s。卡内可行程 ~330pt ⇒ 走完全程 ~25.4s。
const double kGuardMonsterSpeedM1 = 13;

/// m2（绿怪）行走速度。单位：pt/s。⇒ ~22.0s。
const double kGuardMonsterSpeedM2 = 15;

/// m3（灰紫怪）行走速度。单位：pt/s。⇒ ~19.4s；确保「什么都不做」的孩子
/// 也会被偷（负反馈存在），但认真打必然全灭。
const double kGuardMonsterSpeedM3 = 17;

/// m1 闪避概率。闪避 = 白打一发（有 MISS 演出）；命中概率 = 1 − p。
/// 玄参 2026-11-12 裁定（反馈第 5 条）：馋光鼠 15% 太好打，提到 22%。
/// 玄参 2026-11-12 **第二轮**（B13.13 第 5 条）：22% 手感仍差 —— 真机 4 只馋光鼠
/// 打了一整波零 MISS（开火冷却 300ms ⇒ 每只只挨 ~3 发，`0.78³ ≈ 47%` 的怪
/// 一发 miss 都不出，4 只全不 miss 一点都不稀奇），提到 **35%**。
/// 🔴 35% 超过 m2（0.25）是**有意的**：馋光鼠的物种设定就是「灵活偷光、
/// 难打中、血最薄」（TTK 仍是三档最短），闪避是它的专属特性，不再坚持
/// 「22/25/35 递增」的旧梯度叙事。
const double kGuardDodgeProbM1 = 0.35;

/// m2 闪避概率。
const double kGuardDodgeProbM2 = 0.25;

/// m3（贪婪鼬）闪避概率。
///
/// 🔴 B13.22（玄参 2026-11-14 第二轮：「贪婪鼬的闪避率修改为 50%」）：
/// B13.21 的 0.45 → **0.50**（**该值已被 2026-11-19 修订取代，见下**）。300ms 开火
/// 冷却下每只约挨 3 发，`0.5³ = 12.5%` 一发都打不中（m1 0.35 是 `0.65³ ≈ 27%`）
/// ——鼬是三档里最难打的稀有精英（出现权重仅 10%），0.50 让「精英感」名副其实；
/// 闪避区间锚随之 0.15~0.50（**B13.22 当时的锚值**）。
///
/// 🔴 **2026-11-19 修订（玄参真机翻案 · 当前生效版 · 口径 C120-14 / bug F205）**：
/// 玄参原话「将贪婪鼬的闪避率修改为 40%，因为实际测试下来，50% 的闪避率太高了，
/// 有点难。闪避率，食叶虫 25%，馋光鼠 35%，贪婪鼬 40%。」⇒ 0.50 → **0.40**。
/// 新值口径：三发全闪避 `0.4³ = 6.4%`（原 0.50 口径的 `0.5³ = 12.5%` 一并更正
/// ⇒ 命中更容易、MISS 明显变少）；闪避区间锚随之 0.15~**0.40**。
/// 历史沿革（留痕）：0.35 → 0.45（B13.21）→ 0.50（B13.22）→ **0.40（2026-11-19）**。
/// 三档最终值：**馋光鼠 0.35 / 食叶虫 0.25 / 贪婪鼬 0.40**。
const double kGuardDodgeProbM3 = 0.40;

/// 子弹命中半径。单位：pt。自瞄前提下这是**容错圈**，不是瞄准难度。
const double kGuardBulletHitRadius = 28;

/// 子弹飞行速度。单位：pt/s。飞完 ~330pt 约 1.1s，节奏不拖。
const double kGuardBulletSpeed = 300;

/// 开火冷却。单位：ms。防连点误触 + 防可刷性（主理人建议口径）。
///
/// ## B8 手感 v2：400 → **300**（数据来自 `test/qa/guard_battle_balance_probe_test.dart`）
/// 最坏阵容 = 5×m3 / HP 5 / 闪避 35%（`kGuardSpawnOffsetsMs` 前 5 项出场）。
/// 100 个 seed（`childId` = `seed-0..99`）测下来：
/// ```text
/// 冷却 400ms ⇒ 100/100 victory，最坏收场 29395ms（余量只剩 605ms）
/// 冷却 300ms ⇒ 100/100 victory，最坏收场 28263ms（余量 1737ms）  ← 采用
/// ```
/// 🔴 治本的是另一件事：**闪避哈希连号不独立**（详见
/// `guard_battle_sim.dart` 的 `_dodgeUniform`）。修 bug **之前**同样配置只有
/// 73/100 victory —— 也就是说「打不完」的锅不该由 HP 背。冷却 300ms 是修完
/// 之后的第二层保险，同时让「每只至少 3 发」的节奏更跟手（3.3 发/秒）。
/// 完整 TTK 表见设计文档 §6.3。
const int kGuardFireCooldownMs = 300;

/// m1 击杀所需命中数（无血条：受击闪白，累计命中即灭，待确认④ 推荐项）。
///
/// ## B8 手感 v2（玄参 2026-11-10 第三轮真机：「一下死太无聊」）
/// 1/2/3 → **3/4/5**。三档仍然递增（m1 最快、m3 最肉），但每只怪至少要吃
/// 3 发 ⇒ 开火有节奏、受击闪白与 MISS 演出才有存在感。
/// 🔴 平衡自检数据（100 seed，实测单怪最坏 TTK / 含闪避）：
/// ```text
///        HP3    HP4    HP5
///  m1    1728   2302   2589  ms
///  m2    2007   2577   2862  ms
///  m3    2848   3131   3414  ms
/// ```
/// 最坏阵容 5×m3（HP5 / 闪避 35%）100/100 在 30s 内清完（最坏 28263ms）。
/// 见设计文档 §6.3「战斗手感 v2」TTK 表与 `test/qa/guard_battle_balance_probe_test.dart`。
const int kGuardMonsterHitsM1 = 3;

/// m2 击杀所需命中数。
const int kGuardMonsterHitsM2 = 4;

/// m3 击杀所需命中数。
const int kGuardMonsterHitsM3 = 5;

/// 各怪**视觉面积系数**（乘在等面积基线 44² = 1936 pt² 上）。
///
/// ## 🔴 B11（玄参第六轮）：馋光鼠「还有点大」⇒ m1 = **0.80**
/// B10/C3 把三怪改成等面积 1936pt²（m1 49.41×39.18 / m2 44×44 / m3 60.93×31.77）。
/// 玄参这轮只对 m1 提了一条：「馋光鼠还有点大」。故不给公式加参数以外的分支，
/// 而是开一张**每档面积系数**表 —— 面积 = `1936 × 系数`，再按素材比例反解：
///
/// | 怪 | 系数 | 面积 | 反解宽 × 高（390 屏） |
/// |---|---|---|---|
/// | m1 馋光鼠 | **0.80** | **1548.8** | **44.19 × 35.04** |
/// | m2 食叶虫 | 1.00 | 1936.0 | 44.00 × 44.00（与 B10 逐位相同） |
/// | m3 贪婪鼬 | 1.00 | 1936.0 | 60.93 × 31.77（与 B10 逐位相同） |
///
/// 🔴 **本表是唯一旋钮**：玄参按单只怪微调只改这里的系数，**不许再改
/// `monsterHeightOf` 的公式**（改公式 = 三只怪一起动，正是他不想的）。
/// 缺省（未列出的 kind）按 1.0。
const Map<String, double> kGuardMonsterAreaFactorByKind = <String, double>{
  'm1': 0.80,
  'm2': 1.0,
  'm3': 1.0,
};

/// 每怪偷取值下限（通道 `steal_<i>` 派生，闭区间整数）。
const int kGuardStealMin = 1;

/// 每怪偷取值上限。
const int kGuardStealMax = 3;

/// 全场偷窃合计封顶。单位：☀。逐怪取 `min(seed 值, 剩余额度)`，超出额度的怪
/// 到门口只演出退场、偷 0；`recordBattleTheft` 落账时再钳一次（双保险）。
const int kGuardStealDailyCap = 3;

/// 守卫战 v2 战斗盐（🔴 上线即冻结）。与 [kGuardDaySaltV2] 平行：
/// 战斗剧本 / 闪避判定的全部通道都走本盐，与 v1 经济派生域隔离。
const String kGuardBattleSalt = '|guard|battle|v1';

// ── 守卫战 v2 · 场景卡 UI 几何（B2；设计文档 §6.1）────────────────────────

/// 场景卡高度。单位：pt。
///
/// ## 演进（玄参真机三轮裁定）
/// * B6 布局 v2：`120~160 取中` = **140**（当时卡内还有顶部条 + 能量点行）；
/// * B7 布局 v3：卡内做减法（删状态条幅 / 卡内开火钮）腾出纵向空间，
///   房子 64 → 88、战士 36 → 72、小怪 24 → 44 ⇒ 卡高 **160**（§6.2 布局 v3）；
/// * B8 布局 v4：玄参「160 上方大片空白」⇒ 卡高**降到房顶高度** = **108**
///   （§6.3 布局 v4）。推导（v4 几何，见 `guard_card_layout.dart`）：
///   ```text
///   卡高 108 = padBottom 10 + 房子 88 + 顶部留给能量点 10
///   房子顶 y = 10；能量点 18pt 放在 y 4..22 ⇒
///     dot.top 4 ≥ 0 ✔ ；dot.bottom 22 ≤ 房子顶 10 + 直径 18 = 28 ✔
///   ```
///   108 是「能量点能放在菜园栅栏上方、且不越出房顶一个直径」的**最小可行值**
///   （再小 dot.top 就会 < 0，能量点被卡顶裁掉）。
/// * B10 布局 v6：`padTop` 10 → **14**（玄参第五轮「房子被削顶」的治本项之二：
///   房子上方要留出真实呼吸位，卡顶不再压着屋顶）⇒ 卡高自动变 **112**。
///   同步改了今日页的上移实现（`Transform` → 缩 `sceneGap`，见 [kGuardCardLift]）。
///
/// 🔴 这是**跨屏宽恒定**的高度（窄卡只按 [kGuardNarrowCardScale] 缩卡内元素，
/// 卡本身高度不变 —— 今日页 ListView 的滚动预算才稳）；也不随字号缩放
/// （文案已全部退出卡面，只剩 `Semantics.label`）。玄参真机验收时可一常量调优
/// （§9.1-R3）。
///
/// ## 🔴 B8 复核：**派生值，不是自由常量**
/// 玄参第三轮之后主理人复核口径：「卡高 = padTop + 房子 + padBottom，禁止再出现
/// 『卡高 160 但房子顶在 62』这种两套账」。故本常量改为三个**几何来源常量**的
/// 求和（[kGuardCardPadTop] + [kGuardCardHouseHeight] + [kGuardCardPadBottom]）：
/// 改房子高度或改留白，卡高**自动**跟着走，没人能再手写一个对不上的数。
/// 求和结果 B10 起为 **112**（= 14 + 88 + 10；B8/B9 的 108 已作废）。
const double kGuardSceneCardHeight = kGuardCardPadTop +
    kGuardCardHouseHeight +
    kGuardCardPadBottom; // = 14 + 88 + 10 = 112

/// 卡顶留白（能量点与卡顶之间的呼吸位）。单位：pt。
///
/// 🔴 与 [kGuardSceneEnergyDotTop] 及 `GuardCardLayout.energyDotSize` 三者联动：
/// `dot.bottom = 14 + 14 = 28`，房子顶 = 本值 **14** ⇒ 点顶边与房顶线齐平。
///
/// ## 🔴 B10（玄参第五轮「房子被削顶」）10 → **14**
/// B9 用 `Transform.translate(0, -16)` 把卡往上挪，`Transform` **不消耗布局空间**
/// ⇒ 卡的顶边被 ListView 视口直接裁掉（房子屋顶被削 + 能量点顶边消失）。
/// B10 删掉 `Transform`，改「把滚动区整体上移」（今日页缩 `sceneGap`），卡顶从此
/// **正好落在视口顶边**、整张卡合法可见；同时本值 10 → 14，房子与卡顶之间多留
/// 4pt 真实呼吸位（玄参「显示区域要往上增大」），卡高 108 → **112**。
///
/// ⚠️ 连带口径变更（已上会）：卡高 +4 与滚动区上移 16 相互抵消后，**下方三张
/// 统计卡整体上移 12pt** —— B9 的「统计卡零位移」要求自 B10 起**作废**。
const double kGuardCardPadTop = 14;

/// 卡底留白（房子 / 战士 / 开始钮共同基线之下的草坪厚度）。单位：pt。
const double kGuardCardPadBottom = 10;

/// 场景卡里房子的渲染高度。单位：pt（跨屏宽恒定，窄卡按等比缩）。
///
/// 🔴 B7 布局 v3 起 64 → 88，v4 不动。布局类的 `houseHeight` 直接引用本值，
/// 房子宽度由素材宽高比推导（88 × 1.7746 ≈ 156.17pt）。
const double kGuardCardHouseHeight = 88;

/// 能量点距卡顶的距离。单位：pt。
///
/// ## 🔴 B8.1 修正：由 4 改 **= [kGuardCardPadTop]（10）**
/// 玄参原话：「能量点显示在家园花园的上方，**不好超出房子的高度**」。
/// 旧值 4 让 18pt 圆点占 `y ∈ [4, 22]`，而房子图顶边在 `y = 10`
/// ⇒ 有 6pt（三分之一）飘在房子图**上方**压着卡顶空带，正是他要修的现象。
/// 改成 10 后点占 `y ∈ [10, 28]`：**点顶边与房顶线逐位齐平、零像素出界**。
///
/// 🔴 判据也随之更正（旧注释写的「`22 ≤ 10 + 18`（不越出房顶一个直径）」是个
/// 自造判据，玄参没这么说）：真正的判据是 **`dot.top ≥ houseRect.top`**。
/// 那 10pt 空带从此只当归一化呼吸位，不再往里塞东西。
const double kGuardSceneEnergyDotTop = kGuardCardPadTop;

/// 能量点锚点的**横向微调位**。单位：pt（正 = 右，负 = 左；默认 0）。
///
/// ## 🔴 B10（丙2）：为什么需要这个旋钮
/// 玄参第五轮要求能量点「锚在整个**花园建筑的视觉中心**」而不是 `houseRect` 的
/// 几何中心。当前实现一律等于 `houseRect.center.dx`（390 屏 = **78.08**），
/// 但玄参按截图量出两圆心中点 ≈ **66~68** —— 差约 10pt。这 10pt 的来源有两类：
///  ① `house.webp` 素材实体在画布内**左右透明边不等**（视觉中心 ≠ 几何中心）；
///  ② 截图量取误差 / 与上一版 18pt 圆点的混淆。
/// 故把「锚点」抽成本常量：改一个数字即可整体左右挪点，**不动** `houseRect`、
/// 不动房子位置、不动跑道几何（`channelLeft` 与能量点完全无关）。
///
/// 🔴 默认 0 = 与 B9 逐位一致（`houseRect.center.dx`）。B10 实测见
/// `test/guard/guard_scene_card_layout_v6_test.dart` ②（dump 六值 + 断言
/// `dot 中点 == houseRect.center.dx + kGuardEnergyDotAnchorDx`）。
///
/// ## 🔴 B11（玄参第六轮）：0 → **20**（`+20`，向右）
/// B10 交付后玄参复核，仍要「整组点再往右让一点」（他看图是**偏左**的：点压着
/// 屋子左半边，右侧空出一块）。B10 我按几何 + PIL 视觉中心（78.08 / 78.48，差
/// 0.39pt）判定锚点无误 —— 那是**几何正确性**的结论；本轮这是**美学位移**，
/// 由玄参拍板，故用本旋钮而不是再动 `houseRect` / 跑道。
/// 生效值：`houseRect.center.dx + 20` = **98.08**（390 屏，两点圆心的中点）。
/// 直径 14 / 间距 6 / 顶边 14 不变（本轮锁定）。
const double kGuardEnergyDotAnchorDx = 20;

/// 场景卡整体上移量。单位：pt（B9/C5 引入，B10 换了实现）。
///
/// 玄参第四轮：「卡顶边和上方插画里那道半圆弧之间还有约 16pt 空隙」。
///
/// ## 🔴 B10：**删掉 `Transform`，改缩滚动区间的留白**
/// B9 的实现是 `Transform.translate(offset: Offset(0, -16))` —— `Transform` **不
/// 消耗布局空间**，卡在 ListView 里仍占 108pt，可它被画到了视口之外 ⇒ ListView
/// 的 `ClipRect` 直接把卡顶（房子屋顶 + 能量点顶弧）裁掉。玄参第五轮报的
/// 「房子被削顶」就是这个（`guard_scene_card_visible_test` 的硬断言因此必须
/// `getRect(cardKey).top >= viewportTop`）。
///
/// B10 改为：今日页把**滚动区整体上移**本值 ——
/// `SizedBox(height: sceneGap - (guard.isVisible ? kGuardCardLift : 0))`。
/// 视口顶边随之上移 16pt，而卡仍在视口内的 y=0 处 ⇒ **卡顶 = 视口顶边**
/// （差值 0，整张卡合法可见），视觉上卡顶同样比 B8 高 16pt。
///
/// ⚠️ 连带：卡高 108 → [kGuardSceneCardHeight] = 112（padTop 10 → 14），
/// 上移 16 − 卡高 +4 = **统计卡整体上移 12pt** —— B9「统计卡零位移」作废。
///
/// ## 🔴 B11（玄参第六轮）：16 → **26**
/// 玄参：「卡还可以再往上一点」⇒ 再来 10pt。机制**不变**（仍是缩 `sceneGap`，
/// 绝不回到 `Transform` —— 那是 B10 削顶的根因）。连带：
/// * 统计卡再上移 10pt（相对 B9 基线累计 **22pt**）；
/// * 卡顶仍然 **== 视口顶边**（不裁剪这条硬断言不变）；
/// * 卡顶 → 屋顶仍 14（[kGuardCardPadTop] 本轮锁定不动）。
const double kGuardCardLift = 36;

/// 战士三态素材的 **alpha 加权质心 x**（归一化：0 = 素材画布左缘、1 = 右缘）。
///
/// ## 🔴 B11/C4：为什么需要这张表（玄参「攻击时人往左挪了」）
/// 三种状态是**各自裁到自己的实体框**的：攻击帧的实体框里除了身体还有**挥出去的
/// 兵器**（512 宽 vs 待机 362 宽，宽 41%）。`BoxFit.fitHeight` 再把这幅图**居中**
/// 放进绘制框时，身体就被推离中轴 —— 居中永远对不齐，因为**身体在两幅画布里的
/// 位置本来就不同**（配准差在素材里，不在定位公式里）。
///
/// 量出来的差（`tools/measure_soldier_centroid.py`，`alpha > 128` + alpha 加权）：
///
/// | 状态 | 画布 | 质心 px | **归一化 fx** | 512 参考 | 宽高比 |
/// |---|---|---|---|---|---|
/// | idle（19 帧平均） | 362×372 | 201.23 | **0.5559** | 284.61 | 0.9731 |
/// | attack | 512×349 | 225.27 | **0.4400** | 225.27 | 1.4670 |
/// | win | 512×429 | 238.61 | **0.4660** | 238.61 | 1.1935 |
///
/// 按「实体框居中」渲染时身体相对绘制框中轴的偏移 = `(fx − 0.5) × 绘制宽`：
/// idle **+3.70pt** / attack **−5.99pt** / win **−2.76pt** ⇒ 攻击时身体比待机
/// **左移 9.69pt**（= 玄参看到的「往左挪了一点」）。
///
/// ## 用法（唯一消费点）
/// `GuardCardLayout.soldierStateAlignShiftX(state, paintHeight)` 把质心推到绘制框
/// 中轴（= `soldierRect.center.dx`）；三态必然共用同一条竖线，兵器怎么挥都不影响。
///
/// 🔴 **换素材（改名 / 重导 / 重裁）必须**：重跑 `tools/measure_soldier_centroid.py`
/// → 更新本表 → 重跑 `test/guard/guard_soldier_state_align_test.dart`
/// （该测试会在 Dart 侧独立重算质心并与本表比对，常量过期即红）。
const Map<String, double> kGuardSoldierStateCentroidX = <String, double>{
  /// 待机（`soldier_idle/frame001..019`，19 帧质心的算术平均）。
  'idle': 0.5559,

  /// 站立静态（`soldier_stand.webp`；B12 新增 —— 战斗中的「端枪站立」专用图，
  /// 玄参：「攻击情况下站立动作用单独的那张站立待机图，不要动作帧里的图」）。
  'stand': 0.5262,

  /// 攻击（`soldier_attack.webp`）。
  'attack': 0.4400,

  /// 胜利（`soldier_win.webp`）。
  'win': 0.4660,
};

/// 战士三态素材画布的**宽高比**（`w / h`，裁边后画布）。
///
/// 用途：`BoxFit.fitHeight` 下「绘制宽 = 绘制高 × 本值」——质心对齐的位移量
/// 必须乘以**绘制宽**才是 pt。🔴 与素材绑定（换图要同步改；`qa/guard_asset_solid_ratio_test`
/// ⑤ 与 `guard_soldier_state_align_test` ② 都会钉）。
const Map<String, double> kGuardSoldierStateAspectRatios = <String, double>{
  'idle': 362 / 372, // 0.9731
  'stand': 512 / 487, // 1.0513（B12 新增）
  'attack': 512 / 349, // 1.4670
  'win': 512 / 429, // 1.1935
};

/// 终局横幅的停留时长（无死亡演出时的 `onFinished` 延迟）。单位：ms。
///
/// 玄参：Victory / Retreat 横幅先上屏，让孩子看清再切结算卡。
/// 🔴 B10/D1：若终局由「最后一只怪被打死」触发，则改按 [kGuardDeathFleeMs]
/// （800ms）延迟 —— 让逃跑演出**播完**才交回页面（ticker 必须活到那一刻，
/// 否则演出会冻在第 0 帧）；到点撤退 / 中止没有死亡演出 ⇒ 本值 900ms 不变。
const int kGuardEndBannerDwellMs = 900;

// ── D1 死亡逃跑演出（B9；纯渲染层，sim 零字段）────────────────────────────

/// 怪被击灭后「转身逃跑 + 淡出」的总时长。单位：ms（到点从树上摘掉）。
///
/// 🔴 纯演出：sim 的 `dead` 相位与冻结坐标**一个字节不动**，
/// 本段动画只是渲染层按 `deathT` 推出来的，同 seed 必然逐位一致。
const int kGuardDeathFleeMs = 800;

/// 死亡态水平翻转后向右逃跑的水平位移。单位：pt（在 [kGuardDeathFleeRunMs] 内线性）。
const double kGuardDeathFleePt = 60;

/// 逃跑位移的线性时长。单位：ms（比 [kGuardDeathFleeMs] 短 100ms ⇒ 末段原地淡出）。
const int kGuardDeathFleeRunMs = 700;

/// 死亡后开始淡出的延迟。单位：ms（前 200ms 保持不透明，能看清「转身」）。
const int kGuardDeathFadeStartMs = 200;

/// 小怪换道（lane shift）的单次过渡时长。单位：ms（玄参要求 300~500ms 平滑插值）。
///
/// 🔴 纯**轨迹插值**时长，不参与任何事件调度 ⇒ 不引入时钟、不影响确定性：
/// 换道计划在剧本派生时按 [kGuardBattleSalt] 的哈希通道一次性算好，
/// `_monsterYAt(t)` 仍是 `t` 的纯函数（同一 seed 逐位可重放）。
const int kGuardLaneShiftMs = 400;

/// 每只怪的换道次数下限（玄参「行进中做 1~2 次换道」）。
const int kGuardLaneShiftCountMin = 1;

/// 每只怪的换道次数上限。
const int kGuardLaneShiftCountMax = 2;

/// 第 1 次换道发生的「行程进度」区间（相对该怪从出场到门口的时长）。
const double kGuardLaneShiftFirstFracMin = 0.25;

/// 第 1 次换道进度上限。
const double kGuardLaneShiftFirstFracMax = 0.45;

/// 第 2 次换道进度下限（与第 1 次拉开距离，避免两次插值叠在一起）。
const double kGuardLaneShiftSecondFracMin = 0.55;

/// 第 2 次换道进度上限。
const double kGuardLaneShiftSecondFracMax = 0.80;

/// 场景卡圆角半径。单位：pt（与三张状态卡同底色系的卡形）。
const double kGuardSceneCardRadius = 20;

/// 能量点直径。单位：pt（点亮 = 金色实心 / 未点亮 = 灰色描边；PRD §5）。
const double kGuardSceneEnergyDotSize = 28;

/// 开火大圆钮直径。单位：pt（战斗态 L3；B2 占位、B3 接线 400ms 冷却）。
const double kGuardSceneFireButtonSize = 64;

// ══════════════════════════════════════════════════════════════════════════
// 高级宝箱（Guard-B13.11 · 宝箱与结算演出批次）
//
// 真源：`docs/花园守卫_宝箱与结算演出_增量设计_v1.md` §3 / §4
// 裁定：玄参 2026-11-11（第九轮）· **三处覆写见下方逐条注释**
//
// 🔴 概率只在这里出现一次：领域派生（`domain/services/guard_chest.dart`）、
//    经济测算与单测全部读本段常量，**不得各写一个字面量**（单测里的期望值
//    例外：断言写死字面量，防「实现改错、测试跟着变绿」）。
// ══════════════════════════════════════════════════════════════════════════

/// 完整版档出现**高级宝箱**的概率（免费档恒普通宝箱，判据见
/// `deriveGuardChest`：`isPremium && u < 本值`）。
///
/// 🔴 **玄参 2026-11-12 B13.14 裁定**：20% → **30%**（同批：宝箱内双券 10%→20%、
/// 碎片 5%→10%；「必掉一张 buff 券」由「付费必掉券」（
/// [kGuardDropNothingRatePremium] = 0）天然满足，无需新通道）。
const double kGuardChestPremiumChance = 0.30;

/// 高级宝箱内再掉**第二张 buff 券**的概率（🔴 B13.14：= 全局 30% × 20% = **6%/天**）。
///
/// 🔴 这是 Guard-B13.10「10% 双券」的**新落点**：掉落层（`deriveGuardRoll`）
/// 已不再产生第二张券，双券从「付费普惠加成」变成「高级宝箱专属奖池」。
/// 沿革：全局 10%/天（原） → 2%/天（B13.11：20% × 10%）→ **6%/天**（B13.14：
/// 30% × 20%，玄参 2026-11-12 裁定）。
const double kGuardChestBonusChance = 0.20;

/// 高级宝箱内掉**植物碎片**的概率（🔴 B13.14：= 全局 30% × 10% = **3%/天**，
/// 数量 1~2 各半 ⇒ E[碎片] = 0.045 片/天）。
const double kGuardChestFragmentChance = 0.10;

/// 高级宝箱内掉**植物种子**的概率（= 全局 1%/天 ≈ 100 天一颗）。
///
/// 🔴 **玄参 2026-11-11 覆写**：设计文档原值 1%（= 全局 0.2%/天 ≈ 500 天一颗，
/// 孩子可能一辈子看不到），裁定改为 **5%**。改回 0.01 会让「种子」在真机上
/// 事实上不存在。
/// 🔴 **B13.14（2026-11-12）**：宝箱出现率 20%→30% ⇒ 全局种子率变为
/// 30% × 5% = **1.5%/天**（≈ 67 天一颗），箱内概率 5% 不变。
const double kGuardChestSeedChance = 0.05;

/// 高级宝箱碎片数量下限（片/次）。
const int kGuardChestFragmentQtyMin = 1;

/// 高级宝箱碎片数量上限（片/次）。
///
/// 🔴 **玄参 2026-11-11 覆写**：设计文档原值「固定 1 片」，裁定改为
/// **1~2 片随机（各 50%）**。数量掷骰走独立通道
/// [kGuardChannelChestFragmentQty]（不与「5% 闸门」共用 `u`，否则
/// 「命中日必出 2 片」）。
const int kGuardChestFragmentQtyMax = 2;

// ── 种子物种池（档位已逐条核对 `lib/data/local/plant_seed.dart` 的 `rarity:`）──

/// 普通档种子池（4 种，**刻意排除 `species_sunflower` 向日葵**）。
///
/// 🔴 排除理由：向日葵是初始物种、人人已有 ⇒ 落到它必然触发「重复种子自动
/// 分解」，把一颗**种子券**降级成 3 片碎片（普通物种种植价 = 10 片）。
/// 保留它等于让「普通档 50%」里有 1/5 的份额悄悄缩水。
const List<String> kGuardSeedSpeciesCommon = <String>[
  'species_tomato',
  'species_strawberry',
  'species_rose',
  'species_blueberry',
];

/// 精英档种子池（6 种，对应 `rarity: Rarity.rare`；2026-11-20 增大王花）。
const List<String> kGuardSeedSpeciesPremium = <String>[
  'species_moon_orchid',
  'species_coral_orchid',
  'species_jade_hydrangea',
  'species_grape',
  'species_lotus',
  'species_rafflesia', // 2026-11-20 大王花（精英档）
];

// ── 确定性通道名（🔴 一经写入即冻结）──────────────────────────────────────
//
// 与 `thief` / `drop` / `sun` / `growth` / `win` / `target_plant` 六个旧通道
// **互不相关**；也刻意与旧的双券通道 `drop_bonus_gate` / `drop_bonus_pick`
// 脱钩（旧通道常量保留在 `entities/guard_drop.dart`，但已停止调用 —— 删除会让
// 历史 `deriveGuardRoll` 的结果不可重放）。
//
// 🔴 **冻结**：改了任何一个字符串 = 让历史每一天的宝箱档位 / 奖励内容全部重掷
// （同一 dayKey 在不同版本上得到不同的经济结果）。只能**追加**，不能改名。

/// 通道：宝箱档位（20% 高级）。
const String kGuardChannelChestTier = 'chest_tier';

/// 通道：高级宝箱的**首张券**（B13.20 新增，🔴 只能追加不能改名）。
///
/// B13.20 起「免费券只在高级宝箱」：高级宝箱的首张券从**全券池 9 种**等概率
/// 挑（普通宝箱池只有 5 种非免费券），复用 `drop` 通道会与普通宝箱的取值绑死，
/// 故单开一条通道。改名字符串 = 历史高级宝箱日的首张券全部重掷。
const String kGuardChannelChestFirstPick = 'chest_first_pick';

/// 通道：高级宝箱内「第二张券」的 10% 闸门。
const String kGuardChannelChestBonusGate = 'chest_bonus_gate';

/// 通道：第二张券「挑哪种」（从除首张外的 4 种券里等概率挑）。
const String kGuardChannelChestBonusPick = 'chest_bonus_pick';

/// 通道：高级宝箱内「碎片」的 5% 闸门。
const String kGuardChannelChestFragmentGate = 'chest_fragment_gate';

/// 通道：碎片**数量**（[kGuardChestFragmentQtyMin] / [kGuardChestFragmentQtyMax]
/// 各 50%）。
///
/// 🔴 **玄参 2026-11-11 新增通道**（设计文档原值「固定 1 片」无此通道）：
/// 与 5% 闸门分通道 ⇒ 「命中碎片」与「命中 2 片」互不相关（复用同一个 `u`
/// 会让命中日 100% 出 2 片）。
const String kGuardChannelChestFragmentQty = 'chest_fragment_qty';

/// 通道：高级宝箱内「种子」的 5% 闸门。
const String kGuardChannelChestSeedGate = 'chest_seed_gate';

/// 通道：种子档位（普通 / 精英各 50%）+ 具体物种（档内等概率）。
///
/// 一个 `u` 同时决定两件事：`u < 0.5` ⇒ 精英档；`(u × 2) 的小数部分` ⇒ 档内物种。
/// 这样每档只需一个通道，且两者天然不相关（同一 `u` 的两段互相独立）。
const String kGuardChannelChestSeedPick = 'chest_seed_pick';

// ══════════════════════════════════════════════════════════════════════════
// 宝箱演出（Guard-B13.11 T03 · 纯表现层：不落盘、不参与任何经济判定）
//
// 真源：`docs/花园守卫_宝箱与结算演出_增量设计_v1.md` §7（演出规格）
// 本段只被 `presentation/child/widgets/guard_chest_stage.dart` 与页面阶段机消费，
// 领域层（`domain/`）**不得** import 这些常量 —— 演出时长不构成任何经济口径。
// ══════════════════════════════════════════════════════════════════════════

// ── 素材契约（与 `test/m3/guard_chest_assets_guard_test.dart` 的 A-01..A-07 同源）──

/// 普通宝箱帧目录（30 帧 512² WebP；静态展示帧 = `frame001.webp`）。
const String kGuardChestNormalDir = 'assets/guard/chest_normal';

/// 高级宝箱帧目录（30 帧 512² WebP，体积约为普通档 3.4 倍）。
const String kGuardChestPremiumDir = 'assets/guard/chest_premium';

/// 每档帧数（`resolveFxFrames` 的 `fallbackCount`；真值由 AssetManifest 实测）。
///
/// ⚠️ 只用于「清单读不到」时的兜底：玄参补帧 / 删帧后**不必**改本常量。
const int kGuardChestFrameCount = 30;

/// 宝箱帧扩展名（PNG 720² → WebP 512²，管线 `tools/convert_guard_chest.py`）。
const String kGuardChestFrameExt = 'webp';

// ── 阶段时长 ──────────────────────────────────────────────────────────────

/// 宝箱落下总时长。单位：ms（240ms 加速下落 + 150ms 回弹 + 收尾，§7.3）。
const int kGuardChestDropMs = 600;

/// 落下起点（相对落点的纵向位移；负值 = 在落点之上）。单位：pt。
///
/// 🔴 **B13.12（玄参第六轮反馈）**：宝箱不再从屏幕外掉下来，只在**场景卡内**
/// 演出 —— 起点 = `−(边长 76 + 顶部余量 12)` = **−88**，起手瞬间箱子底边正好
/// 压在卡顶线上（整只在卡矩形之外，被 `ClipRect` 裁掉），随即落进卡内。
/// ⇒ 观感仍是「从天而降」，但**只落在小怪进攻的那一格**。
const double kGuardChestCardDropStartDy =
    -(kGuardChestCardBoxSide + kGuardChestCardTopReserve); // = -(76 + 12) = -88

/// 落下段占 [kGuardChestDropMs] 的比例（0.4 × 600ms = 240ms 加速下落 / §7.3）。
const double kGuardChestDropFallRatio = 0.40;

/// 回弹段结束点占 [kGuardChestDropMs] 的比例（0.65 × 600ms = 390ms；
/// 240ms 落定 + 150ms 回弹 = 390ms，剩下 210ms 是「回弹收尾」的可见余韵）。
const double kGuardChestDropBounceEndRatio = 0.65;

/// 落地回弹幅度。单位：pt（轻微 —— 玄参「带一点点回弹就行」）。
const double kGuardChestDropBouncePt = 8;

/// 宝箱静止期呼吸一圈的时长。单位：ms（±2pt 上下浮动 + ±1.5° 轻转，§7.4）。
const int kGuardChestIdleBreathMs = 1600;

/// 无操作自动开箱的等待时长。单位：ms（§7.4；**无倒计时数字**，是惊喜不是压力）。
const int kGuardChestAutoOpenMs = 8000;

/// 开箱动画总时长。单位：ms（30 帧摊 5000ms ⇒ 166.7ms/帧 ≈ 6fps，§7.5）。
///
/// 🔴 Q-03 已裁定（玄参 2026-11-11）：保持 5000ms / 30 帧。
/// 音效实测 5.198333s ⇒ 尾部溢出 198ms（玄参已接受：卡弹出时余音未落）。
const int kGuardChestOpenMs = 5000;

/// 开箱音效音量（0~1）。
///
/// 🔴 Q-04 已裁定（玄参 2026-11-11）：**0.5**（设计文档原写 0.6，真机听过后
/// 下调）。参照：`guardHit` 0.25「有点大」⇒ 开箱是主音效但不宜喧宾夺主。
const double kGuardChestOpenVolume = 0.5;

/// 宝箱**落地**音效音量（0~1）。
///
/// 🔴 **0.5**（2026-11-12 玄参 B13.13 第 1 批反馈第 3 条裁定：落地音也改 0.5，
/// 与开箱音效同口径）。首版曾定 1.0，玄参真机听感偏大。
/// [kGuardChestOpenVolume] 的 0.5 是玄参针对 5s 开箱长音效单独裁定的（怕盖住
/// 演出），现在两个音效统一 0.5，但仍是**两个独立常量**（后续单独调不串味）。
const double kGuardChestLandVolume = 0.5;

/// 向日葵战士**攻击**音效（`guard_attack.mp3`，开火受理即播）的音量（0~1）。
///
/// 🔴 **0.35**（2026-11-12 玄参 B13.18 两轮裁定：首版 1.0「有点大」→ 0.5；
/// 素材换成 `攻击音效02.mp3` 后再降「比现在的声音再小一些」→ 0.35）。
const double kGuardAttackVolume = 0.35;

/// 向日葵战士**受击**音效（`guard_soldier_hit.mp3`，怪到门贴住战士时播）的
/// 音量（0~1）。
///
/// 🔴 **0.35**（玄参 2026-11-16 拍板「与攻击音同档」：受击与攻击同为高频短促
/// 反馈音，取 [kGuardAttackVolume] 同值 0.35，连击不炸耳；播放走叠加池
/// `playSfxOverlap`，与 B13.18 攻击音同款接线）。
const double kGuardSoldierHitVolume = 0.35;

/// 战斗背景音（`guard_attack.mp3`，B13.14 换为跑步音效 30.09s）的音量（0~1）。
///
/// 🔴 **0.1**（2026-11-12 玄参 B13.17 裁定「进攻的脚步声修改为 0.1，声音还是大」：
/// 0.2 → 0.1）。沿革：B13.6 接入时未显式设音量 = 默认 1.0 → B13.15 降 0.3 →
/// B13.16 降 0.2 → **B13.17 降 0.1**。与击中音 0.25、宝箱音 0.5 各自独立
/// （常量互不复用）。
const double kGuardBattleBgmVolume = 0.1;

// ── 卡内落点几何（宝箱只在**场景卡**里演，B13.12 / §7.3 改口径）────────────
//
// ## 🔴 玄参第六轮原话（2026-11-12）
// 「宝箱现在设计的是浮现在整个屏幕画面的最上面，我想的是只出现在**小怪进攻的
// 位置**就可以了，不用全屏。」
// ⇒ 「小怪进攻的位置」在几何上就是**场景卡**（[kGuardSceneCardHeight] = 112）：
// 战斗层 `GuardBattleField` 占满整张卡面，小怪的车道 / 到门判定全在卡内。
// 故宝箱的落点、边长、落下起点**全部按卡高 112 推导**，不再按屏幕宽高取。
//
// 🔴 旧的四条按屏幕口径的常量（`kGuardChestBoxWidthRatio` = 0.46 /
// `kGuardChestBoxMaxSide` = 200 / `kGuardChestBottomRatio` = 0.22 /
// `kGuardChestBottomMaxPt` = 320）已随本轮**删除**：全屏落点不再存在，
// 留着只会让人以为还有第二条摆放口径。

/// 宝箱静止时的方框边长。单位：pt。
///
/// 🔴 **66**（2026-11-12 玄参 B13.15 第 3 条裁定「有点大，缩小一些」：
/// 76 → 66，−13%）。原值 76 曾是派生式（卡高 112 − 底部 24 − 顶部余量 12），
/// 但三个裁定值各自独立演化后派生关系已不成立 —— 改为**写死**（K23：
/// 「常量是定出来的」），三个尺寸不再互相绑架；顶部余量仍由
/// [kGuardChestCardTopReserve] 单独管（回弹 8 + 呼吸 2 + 安全 2）。
///
/// 窄卡（卡宽 ≤ 380）随 `GuardCardLayout.scale`（0.85）等比缩到 **56.1** ——
/// 与卡内其他元素同一口径（「只缩元素、不缩卡高」），由
/// `GuardChestStage.boxSideOf()` 派生，**不要在这里写死第二个数**。
const double kGuardChestCardBoxSide = 66;

/// 宝箱静止时**底边距卡底**的距离。单位：pt。
///
/// 🔴 **16**（2026-11-12 玄参 B13.15 第 3 条裁定「位置有点高，好像没有落地」：
/// 24 → 16，下移 8pt 更贴卡底）。底边 y = 112 − 16 = **96**，站在草地上、
/// 「点一下打开」提示带（卡底 14pt，y ≥ 98）之上 —— 不盖字。
const double kGuardChestCardBottomInset = 16;

/// 宝箱中心相对「插旗槽位」中心的**向左偏移**。单位：pt。
///
/// 🔴 **15**（2026-11-12 玄参 B13.15 第 3 条裁定「位置也有点太靠右边了，
/// 再往左挪动 15pt」）。390 卡：旗心 350 → 宝箱中心 **335**，
/// `left = 335 − 33 = 302`（沿革：218.17 → 276 → 312 → 302）。
const double kGuardChestCardCenterShiftPt = 15;

/// 宝箱**顶边之上**预留的位移余量。单位：pt。
///
/// 12 = 落地回弹 8（[kGuardChestDropBouncePt]）+ idle 呼吸 2 + 2 安全
/// ⇒ 宝箱最「跳」的那一帧仍然不出卡顶（`ClipRect` 不会切到箱子）。
const double kGuardChestCardTopReserve = 12;




// ══════════════════════════════════════════════════════════════════
// 许愿树 · 数值单点（架构 A7.2 / PRD W22；字面量全仓只出现在本文件）
// ══════════════════════════════════════════════════════════════════

/// 挂载位基数（Lv.0）；阶梯拐点只取 [kFocusLevelTitleLevels]。
/// 🔴 玄参 2026-11-30 晚拍板：付费档与免费同速逐级 +1（原「完整版倍数」
/// `kWishSlotPremiumMultiplier` 已弃用并从本文件删除），两档只是天花板不同，
/// 剩余付费额度顺延至 Lv20 / Lv25 / Lv30 / Lv35 / Lv40。
const int kWishSlotBaseFree = 1;

/// 满级天花板（矩阵登记 / 买断页展示，并作为 `wishSlotQuotaFor` 的钳制上限）。
/// 🔴 玄参 2026-11-30 拍板：**普通用户 5 个蛋、付费用户 10 个蛋**（口径
/// 从「10 / 20」收紧；2026-11-30 晚再拍板付费取消 ×2 提前到顶，改为与免费
/// 同速逐级 +1、剩余 5 颗顺延到 Lv20~40 五个节点）。
const int kWishSlotMaxFree = 5;
const int kWishSlotMaxPremium = 10;

/// 目标值区间（6 个，唯一真源）。
const int kWishGoalFocusMinutesDefault = 30;
const int kWishGoalFocusMinutesMin = 10;
const int kWishGoalFocusMinutesMax = 600;
const int kWishGoalTaskCountDefault = 3;
const int kWishGoalTaskCountMin = 1;
const int kWishGoalTaskCountMax = 5;

/// 愿望任务条数上限（与目标值上限相互独立）。
const int kWishTaskMaxCount = 5;

/// 目标调整护栏（PRD Q21 / Q29）。
const int kWishTargetUpscaleMaxFactor = 3;
const double kWishTargetUpscaleMaxRatioPerEdit = 0.5;

/// M1 / M2 数值（许愿树最小规则集）。
const int kWishTextMinLength = 2;

/// 🔴 v0.3.0（R3-P0-04 / D1）：愿望字数**双阈值**（单位：码点 `runes.length`）。
///
/// 玄参反馈 3：「30 个限制，英文 30 个字母很难写下完整的话」⇒ 汉字放到 100，
/// 英文再放宽到 300（≈ 50~60 词，与 100 汉字的信息量接近）。
/// **取值按当前 App 语言**（不嗅探输入内容 —— 中英混输时内容判定不可测，
/// 见 PRD Q4）：唯一取数入口 [wishMaxTextLength]。
const int kWishTextMaxLengthZh = 100;
const int kWishTextMaxLengthEn = 300;

/// 字数上限的**唯一取数函数**（单一真源 / S2）。
///
/// 🔴 三处必须调用本函数、禁止各写常量，否则会出现「counter 显示可写、提交被拒」：
///  ① 许愿弹层 counter `{count}/{max}`；② 弹层本地 `_tooLong` 校验；
///  ③ 领域 `createWish(maxTextLength: ...)` 的入参（由展示层传入本函数结果）。
///
/// 仅 `en` 取 300，其余语言（含 zh / 未来新增语言）取 100。
int wishMaxTextLength(String languageCode) =>
    languageCode == 'en' ? kWishTextMaxLengthEn : kWishTextMaxLengthZh;

const int kWishDuplicateLookbackDays = 30;
const int kWishPendingAgeWarnDays = 7;
const int kWishPoolMilestoneStep = 3;
const int kWishSoftGateMinPlants = 1;
const int kWishProgressPercentMax = 100;

/// v0.2.0 · 花园右上角天气下方新入口数值单点（R-P0-05 / S8）。
///
/// 玄参 2026-11-20 二次真机反馈：原 48 比天气徽标容器
/// `kGardenWeatherBadgeIconSize`（56，定义在 presentation/widgets/
/// garden_weather_badge.dart）小一圈，两个圆角方块视觉不等大。这里**对齐到 56**
/// （core 常量层不反向 import presentation，故写同值并在此注明同源；测试断言两者相等
/// 防漂移）。渲染时仍乘 `uiScaleOf(context)`，与天气徽标等比放大。
const double kWishTreeWeatherEntrySize = 56;

/// 许愿树位图的**显示盒边长**（× `uiScaleOf`）= **52**（原 26 太小太糊）。
///
/// `wish_tree_icon.webp` 是 2048² 画布，树 alpha bbox 只占 70.7%×69.8%；
/// 26 盒里树实际仅 ≈18dp。52 盒内树 ≈36dp，接近天气位图在 56 盒里的视觉主体
/// （26~40dp），且 52 < 56 容器边长、透明留白保证不顶边。仍走 `BoxFit.contain` +
/// 显式宽高，不走 C13 归一管线（UI 图标非植物盆图）。
const double kWishTreeWeatherEntryIconSize = 52;

/// 簇内相邻两个「图标+文字」组之间的纵向间距（v0.3 保留）。
const double kGardenTopEntryGap = 12;

/// 🔴 v0.3.0 新增（R3-P0-11②）：图标与其**下方单行文字**之间的间距。
const double kGardenTopLabelGap = 4;

/// 🔴 v0.3.0 新增（R3-P2-01）：S1「想让爸爸妈妈帮帮忙？让他们看看你的愿望吧」
/// 轻提示的**显示窗口**（天）。挂树满这么多天后自动隐藏，且**不出现替代催促文案**。
const int kWishStateHintDays = 7;

// 🔴 v0.3.0 **已废弃**：`gardenDebugEntryTop(double weatherBadgeSize)`（原
// 「12 + 徽标尺寸 + 新入口尺寸 + 2×gap」绝对偏移法）。根因：徽标实际渲染高是
// `kGardenWeatherBadgeIconSize * uiScaleOf(context)`，而偏移量用的是**未缩放**
// 常量 ⇒ `uiScale > 1`（平板 iPad 11″ = 1.3）时下方元素必被压住（玄参反馈 5）。
// 现改为右上角**单个 `Positioned` + `Column` 簇**，堆叠由布局保证、无常量可漂移
// （见 `presentation/child/widgets/wish_top_entry_cluster.dart`）。

// ══════════════════════════════════════════════════════════════════
// 许愿树 · 达成触发方（fulfill_source）—— 🔴 判定孪生铁律：同源常量
// ══════════════════════════════════════════════════════════════════
// 🔴 **这 3 个字面量只允许出现在本文件** —— DB 写入侧与埋点 payload 侧
//    各自引用一次即合规；**任何一侧另写字符串字面量都算违规**。
// 🔴 v0.7.0：三者都计入里程碑盖章计数；`fulfillSource` 仅溯源、不用于排除计数。
// 🔴 落库列 = `fulfill_source`（Drift 字段 `fulfillSource`）⇒ Dart 里写
//    `fulfillSource`、SQL 里写 `fulfill_source`，**同一判据两个写法不许串**。

/// 家长点「直接实现」触发达成。
const String kWishFulfillSourceParentAction = 'parentAction';

/// 进度满 100%（果实成熟）触发达成。
const String kWishFulfillSourceProgress = 'progress';

/// 孩子自助达成（「我做到了」）触发达成。
const String kWishFulfillSourceChild = 'child';
