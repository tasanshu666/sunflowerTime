/// M2 音频模块：单例音频服务（§1.1）。
///
/// 持有一个 BGM 播放器与一个 SFX 播放器，供专注页 / 结算页跨页面复用，避免重复
/// new 播放器。所有加载与播放均在 try/catch 内静默降级——当前工程**无任何音频素材**，
/// 资源缺失时静默跳过，不抛异常、不刷日志。
library audio_service;

import 'dart:async';

// audio_session 是 just_audio 的传递依赖（本工程 pubspec 未直接声明）。本轮改动范围
// 不含 pubspec.yaml，故就地忽略「引用了未声明依赖」这条 info 级 lint，不新增依赖声明。
// ⚠️ `AudioSessionConfiguration` 于 D1-v2（冷启动首次 play() 卡 ready 的根因修复）加入：
// 必须声明 Android/iOS 音频会话，否则首次 `play()` 渲染管道不启动（真机日志实锤）。
import 'package:audio_session/audio_session.dart' // ignore: depend_on_referenced_packages
    show AudioSession, AudioSessionConfiguration;
import 'package:flutter/foundation.dart' show visibleForTesting;

import 'package:just_audio/just_audio.dart';

import 'package:sunflower_time/core/constants/prd_params.dart';

/// 氛围音「有限次尝试全部失败」后的**有界重试**间隔（毫秒）。
///
/// ⚠️ 本轮改动文件范围不含 `prd_params.dart`，故就近定义于本文件（后续如需可上收单点）。
const int _kAmbientFailureRetryDelayMs = 1500;

/// 氛围音失败后**额外**重试次数上限（避免首进失败后一直干等 30s 定时器 / 切 tab）。
const int _kAmbientFailureRetryAttempts = 3;

/// 许愿树音「等待本遍播完」的**兜底上界**：曲长未知时按此值估算。
///
/// 实测本曲 10.083250 s；给 15s 是「即使 `duration` 拿不到（平台未上报）也够放完
/// 一遍」的安全估计，不参与任何音质/节奏判定。
const Duration _kWishAmbientDefaultTrackLength = Duration(seconds: 15);

/// 许愿树音「等待本遍播完」的**超时余量**（叠加在曲长之上）。
///
/// 见 `_awaitWishAmbientCompleted`：真机存在「哑起播」（F86：`playing == true`
/// 却从不渲染、也不发 `completed`），无界等待会把循环永久挂住，故留 5s 余量作上界。
const Duration _kWishAmbientCompletionSlack = Duration(seconds: 5);

/// 许愿树音某一轮**失败**后的重试间隔（照花园 [kAmbientRetryDelayMs] 口径：
/// 够平台就绪，又不拖沓）。
const Duration _kWishAmbientRetryGap = Duration(milliseconds: kAmbientRetryDelayMs);

/// 许愿树音**连续失败**上限：达上限即静默放弃本轮循环（页面重进会重建），
/// 避免「每 30s 无意义地空转重试」。
const int _kWishAmbientMaxConsecutiveFailures = 3;

/// C138（玄参真机反馈）：许愿树背景音的播放音量 —— 原满音量 1.0，现减半。
///
/// 🔴 只作用于许愿树**独立播放器** [_wishAmbientPlayer] 的每轮起播设置；花园氛围音
/// [_ambientPlayer]（含 SFX ducking / 恢复）与所有音效音量一概不受影响。
const double kWishTreeAmbientVolume = 0.5;

/// 音效提示（SFX）枚举。每个 cue 映射到 `assets/audio/sfx/<name>`。
///
/// 2026-09-28 新增 5 个 mp3 cue（成长过渡 3 段 + 养护 2 段）；2026-09-29 新增专注页
/// 2 个 mp3 cue（收集 / 结算），并把 `welcomeBack` 由 `.wav` 改为交付实况 `.mp3`。
/// 新 cue 一律 mp3；`wake` / `taskReward` 等尚未交付的既有 wav 保持不动。
enum AudioCue {
  /// 光回罐 / 结算奖励（settle 页 net > 0）。
  taskReward,

  /// 二档送光粒子 / 气泡（专注进度）。
  progress,

  /// 三档「欢迎回来」（= `welcome_back.mp3`）。
  welcomeBack,

  /// 四档唤醒。
  wake,

  /// 成长过渡 · 种子破土成幼苗（花园升级动画配乐）。
  growthSeedToSprout,

  /// 成长过渡 · 幼苗长成成株。
  growthSproutToAdult,

  /// 成长过渡 · 成株绽放盛开。
  growthAdultToBloomed,

  /// 养护 · 浇水（花盆上叠加浇水效果帧时播放）。
  careWater,

  /// 养护 · 施肥。
  careFertilize,

  /// 养护 · 除草（点杂草 → 播除草效果帧 + 音效，2026-10-03 玄参交付）。
  careWeed,

  /// 养护 · 除虫（点害虫 → 播除虫效果帧 + 音效）。
  carePest,

  /// 收集奖励（点头顶阳光 / 碎片 / 种子图标收集时**统一播放**；素材待玄参交付，
  /// `collect_reward.mp3`，2026-10-06 预留——缺失静默跳过）。
  collectReward,

  /// 铲除植物（C29 二次确认后执行铲除时播放；`shovel.mp3`，
  /// 2026-10-07 玄参交付——原始 0.52s 已 apad 填静音至 3.16s 过 ≥3s 红线）。
  shovel,

  /// 种植新植物（种植成功时播放；`cultivate.mp3`，
  /// 2026-10-07 玄参交付——原始 2.95s 已 apad 填静音至 ≥3s（3.25s）过红线）。
  cultivate,

  /// 专注页 · 1/3 进度收集阳光（配 collect 序列帧）。
  focusCollect,

  /// 结算页 · 向日葵庆祝（配 settle 序列帧）。
  focusSettle,

  /// 专注到时 · 结束过渡 5 秒倒计时配音（`5s_countdown.mp3`，2026-10-08 玄参交付，
  /// 实测 4.99s；替代此前的系统「叮」，倒计时缓冲由 3s 改 5s 同日拍板）。
  focusEndCountdown,

  /// 护眼卡 · 全程单配音（`eyecare.mp3` 63.974s，2026-10-09 C43 玄参交付：
  /// 5 段配音已剪辑拼为 1 段，与 640 帧动画同时长播放；旧 5 个 cue 弃用删除）。
  eyeCare,

  /// 护眼卡 · **英文**全程单配音（F152，2026-10-25 玄参交付：`eyecare_en.mp3`
  /// 59.4547s @192kbps，源 −17.58 LUFS +1.97dB 纯增益对齐 zh 的 −15.88 LUFS；
  /// 与英文段 594 帧动画同时长播放，语言选择见 [EyeCareSegmentResolver]）。
  eyeCareEn,

  /// C74 专注等级 · **普通升级**（非称号节点）配音（`default_level_up.mp3`，
  /// 2026-10-14 玄参交付，实测 3.5788s，已按 C35 归一化到 −20 LUFS）。
  ///
  /// 配 `assets/fx/levelUp/defaultLevelUp/` 36 帧；**不发阳光、不写账本**。
  levelUpDefault,

  /// C74 专注等级 · **称号节点**（1/5/10/…/40）配音（`5_level_up.mp3`，
  /// 2026-10-14 玄参交付，实测 4.1796s，实测已 −20.42 LUFS 无需校正）。
  ///
  /// 配 `assets/fx/levelUp/5leveUp/` 41 帧（目录名按交付原样，少一个 `l`）。
  levelUpFive,

  /// 花园守卫 · **击中**小怪（`guard_hit.mp3`，2026-11-11 B13.6 玄参交付）。
  ///
  /// 🔴 只在子弹**真正命中**时播（sim 事件 `hit` / `kill`）；MISS（`dodge`）不播。
  guardHit,

  /// 花园守卫 · **开箱**（`guard_chest_open.mp3`，2026-11-11 玄参交付，实测
  /// 5.198333s）。
  ///
  /// 与 5s 开箱动画**同时**起播（`GuardChestStage` 的 `_open()` 里），音量固定
  /// [kGuardChestOpenVolume]（0.5，Q-04 已裁定）。音效比动画长 198ms ⇒ 结算卡
  /// 弹出时可能还带一点余音，玄参已接受（不做 apad 截断：宁可余音，不可削掉
  /// 尾音的「叮」）。
  guardChestOpen,

  /// 花园守卫 · 宝箱**落地**（`guard_chest_land.mp3`）。
  ///
  /// 🔴 B13.18（2026-11-12 玄参）：资产**换为「宝箱金币音效.mp3」**（玄参重做，
  /// 实测 1.0s ⇒ 🔴 短于 ≥3s 红线（F77）→ `apad=pad_dur=2.2` 补静音尾巴到
  /// **3.2s** 后落盘；首版「宝箱落地音效.mp3」1.358s→3.208s 被整体替换）。
  ///
  /// 播放点：`GuardChestStage` 里 `drop → idle` 的那一刻（`kGuardChestDropMs` 到点，
  /// 约 600ms），音量 [kGuardChestLandVolume]（0.5，B13.13 玄参裁定）。
  guardChestLand,

  /// 花园守卫 · 向日葵战士**发动攻击**（`guard_attack.mp3`，2026-11-12 玄参交付）。
  ///
  /// 播放点：`GuardBattleField._fireNow()`——阳光胶囊开火**被受理**（子弹入队）
  /// 的那一刻；MISS 不回退（打没打中都算「攻击了」）。
  /// 🔴 B13.18 资产沿革：首版素材 0.391833s → `apad` 补到 3.211837s；
  /// 同日玄参换 **`攻击音效02.mp3`**（实测 0.444083s → `apad=pad_dur=2.76` 补到
  /// **3.204082s** 重落盘）。音量 [kGuardAttackVolume]（1.0 → 0.5 → 0.35 两轮下调）。
  guardAttack,

  /// 花园守卫 · 向日葵战士**受击**（`guard_soldier_hit.mp3`，
  /// 2026-11-16 玄参交付「受击音效.mp3」）。
  ///
  /// 播放点：`GuardBattleField._playSoldierHitSfx()`——sim 的 `theft` 事件
  /// （怪到门 = 贴住战士，每怪恰好一次）触发的**叠加池**播放
  /// （[AudioService.playSfxOverlap]，多怪同帧到门只播一次）。
  /// 音量 [kGuardSoldierHitVolume]（0.35，玄参「与攻击音同档」）。
  guardSoldierHit,
}

/// [AudioCue] 到 assets 音频文件路径的映射（相对工程根）。
extension AudioCueX on AudioCue {
  /// 资源路径（pubspec 已注册 `assets/audio/sfx/` 目录）。
  String get assetPath {
    switch (this) {
      case AudioCue.taskReward:
        return 'assets/audio/sfx/task_reward.wav';
      case AudioCue.progress:
        return 'assets/audio/sfx/progress.wav';
      case AudioCue.welcomeBack:
        return 'assets/audio/sfx/welcome_back.mp3';
      case AudioCue.wake:
        return 'assets/audio/sfx/wake.wav';
      case AudioCue.growthSeedToSprout:
        return 'assets/audio/sfx/grow_seed_to_sprout.mp3';
      case AudioCue.growthSproutToAdult:
        return 'assets/audio/sfx/grow_sprout_to_adult.mp3';
      case AudioCue.growthAdultToBloomed:
        return 'assets/audio/sfx/grow_adult_to_bloomed.mp3';
      case AudioCue.careWater:
        return 'assets/audio/sfx/care_water.mp3';
      case AudioCue.careFertilize:
        return 'assets/audio/sfx/care_fertilize.mp3';
      case AudioCue.careWeed:
        return 'assets/audio/sfx/care_weed.mp3';
      case AudioCue.carePest:
        return 'assets/audio/sfx/care_pest.mp3';
      case AudioCue.collectReward:
        return 'assets/audio/sfx/collect_reward.mp3';
      case AudioCue.shovel:
        return 'assets/audio/sfx/shovel.mp3';
      case AudioCue.cultivate:
        return 'assets/audio/sfx/cultivate.mp3';
      case AudioCue.focusCollect:
        return 'assets/audio/sfx/focus_collect.mp3';
      case AudioCue.focusSettle:
        return 'assets/audio/sfx/focus_settle.mp3';
      case AudioCue.focusEndCountdown:
        return 'assets/audio/sfx/5s_countdown.mp3';
      case AudioCue.eyeCare:
        return 'assets/audio/sfx/eyecare.mp3';
      case AudioCue.eyeCareEn:
        return 'assets/audio/sfx/eyecare_en.mp3';
      case AudioCue.levelUpDefault:
        return 'assets/audio/sfx/default_level_up.mp3';
      case AudioCue.levelUpFive:
        return 'assets/audio/sfx/5_level_up.mp3';
      case AudioCue.guardHit:
        return 'assets/audio/sfx/guard_hit.mp3';
      case AudioCue.guardChestOpen:
        return 'assets/audio/sfx/guard_chest_open.mp3';
      case AudioCue.guardChestLand:
        return 'assets/audio/sfx/guard_chest_land.mp3';
      case AudioCue.guardAttack:
        return 'assets/audio/sfx/guard_attack.mp3';
      case AudioCue.guardSoldierHit:
        return 'assets/audio/sfx/guard_soldier_hit.mp3';
    }
  }
}

/// 单例音频服务（M2 音频模块）。
///
/// 设计要点（回归红线）：
/// - **单例**：全局唯一，BGM/SFX 各一个播放器，跨 focus↔settle 不重复初始化；
/// - **非阻塞**：SFX 调用 fire-and-forget，绝不 await；专注引擎 tick 内禁止触碰音频；
/// - **静默降级**：任何加载/播放失败均被 try/catch 吞掉，缺素材不崩、不刷日志；
/// - dispose 由专注页在 [dispose] 时调用，释放播放器，下次使用懒加载重建。
class AudioService {
  /// 播放器工厂（可注入用于测试）。默认使用 just_audio 的 [AudioPlayer]。
  ///
  /// headless 测试环境无音频后端，无法构造真实 [AudioPlayer]（just_audio 的静态方法通道缺
  /// 实现会抛未捕获异常）；测试可注入返回 null 的工厂，验证 [AudioService] 在「无可用播放器」
  /// 时静默降级。生产使用 [instance]（默认工厂）。
  AudioService({AudioPlayer? Function()? playerFactory})
      : _playerFactoryOverride = playerFactory;

  static final AudioService _instance = AudioService();

  /// 全局单例（生产使用默认工厂，构造真实 [AudioPlayer]）。
  static AudioService get instance => _instance;

  /// SFX 播放器默认工厂（一次性短音，保留 just_audio 默认的打断处理）。
  static final AudioPlayer? Function() _defaultPlayerFactory = () => AudioPlayer();

  /// 背景类播放器默认工厂（BGM / 花园氛围音，长驻）。
  ///
  /// `handleInterruptions: false`（A 项，玄参 2026-10-07「音效会打断花园背景音」）：just_audio
  /// 0.9.46 的 [AudioPlayer] 默认会监听音频会话打断事件（来电 / 耳机拔出 / 同会话其它播放器
  /// 激活），命中即 `pause()` 本播放器；花园氛围音被**同 App 内的 SFX 启动**打断正是真机
  /// 「背景音断掉、然后重头开始」的源头。关掉打断处理 → 背景音与 SFX 各播各的、不再互停。
  /// 仅背景类播放器如此；SFX 保留默认（尊重真实系统打断）。
  static final AudioPlayer? Function() _defaultBackgroundPlayerFactory =
      () => AudioPlayer(handleInterruptions: false);

  /// 测试注入的播放器工厂（可选）：给定时**统一**用于 SFX 与背景类播放器
  /// （headless 测试注入 `() => null` 验证「无可用播放器」时静默降级）。
  final AudioPlayer? Function()? _playerFactoryOverride;

  AudioPlayer? _sfxPlayer;
  AudioPlayer? _bgmPlayer;
  AudioPlayer? _ambientPlayer;

  /// 许愿树页专属背景音播放器（C137）。
  ///
  /// 🔴 **必须是独立实例**，绝不复用 [_ambientPlayer]：花园氛围音有一整套防护
  /// （[_ambientStarting] 重入闸门 / [_ambientGeneration] 代际 / F133 iPad 僵尸门 /
  /// SFX ducking 音量恢复 / 自愈监听），两套音共用一个播放器会互相 `stop()`、
  /// 互相覆盖 `setAsset`、互相把对方的状态事件判成「被打断」——必然出 bug。
  /// 两个 `AudioPlayer` 各自持有独立的平台播放器（`_RecPlayer` / 原生 id 不同），
  /// 因此「一方的 stop / setAsset 不影响另一方」是**结构保证**，不靠时序运气。
  AudioPlayer? _wishAmbientPlayer;
  bool _soundOn = true;
  bool _bgmOn = false;
  bool _bgmPlaying = false;

  // ── SFX「代际」闸门（F116；玄参 2026-10-13 转来孩子真机反馈）─────────────────
  /// SFX 播放**代际计数器**：每次 [playSfxPaths] **同步**递增一次（先于一切 `await`）。
  ///
  /// 语义 = 「谁号大谁说话」：[playSfxPaths] 起手记住自己的号，之后**每个 `await` 间隙**
  /// 都比对一次，一旦过期（已有更新的请求发起过）立刻**让位退出**——尤其**绝不**在
  /// 过期后还去 `player.stop()`，否则会把别人刚起播的音频掐断。
  ///
  /// ⚠️ 回放真实事故（玄参 2026-10-13 孩子真机反馈「专注中手动结束 → 护眼只有动画没声音」，
  /// 出现 3 次）：SFX 全局只有**一个共享播放器**，而首次 `_sfx` 要连做三步平台调用
  /// （配音频会话 / 建播放器 / 清资产缓存，几百 ms 级）。手动结束路径上
  /// 「结算页 focus_settle」先发起、卡在首次初始化；「护眼卡 eyecare」后发起却**抢先起播**
  /// → 前者醒来后照旧 `stop()`，把护眼配音掐断；护眼动画由 `FrameSequencePlayer` 的 Ticker
  /// 独立驱动，不受影响 → 孩子看到「有动画、没声音」。胜负取决于两边首次平台调用的快慢
  /// → 概率性偶发（约一半）。详见 bug 记录表 F116。
  int _sfxGeneration = 0;

  /// ⚠️ 语义 = 氛围音**正在加载 / 起播**的窗口标记（[_playGardenAmbient] 起播前置 true、
  /// `finally` 置 false），**非**「稳态在播」。判「是否在播」请用 [_ambientAudible]。
  bool _ambientPlaying = false;

  /// 是否处于「SFX ducking」压低态（氛围音被压到 [kSfxDuckAmbientVolume] 且尚未恢复）。
  /// 连续多次 SFX 只压低一次（不堆叠 setVolume），故需此态位；起播 / stop / dispose 复位。
  bool _ambientDucked = false;

  // ── 后台/锁屏暂停（F70，玄参 2026-10-05 反馈「花园页锁屏/退后台背景音乐还在响」）──

  /// 是否处于「后台挂起」状态（退后台/锁屏后为 true；此时一切新的播放请求被闸门拦下）。
  ///
  /// 为什么要闸门：花园页的 30s 氛围音定时器在后台仍会触发（Timer 不因退后台停止），
  /// 若只 stop 不拦新请求，背景音乐会在后台被定时器重新拉起（玄参实测的 bug 本体）。
  bool _suspendedForBackground = false;

  /// 暂停前 BGM 是否在播（回前台据此恢复）。
  bool _bgmWasPlayingBeforeBackground = false;

  /// 暂停前氛围音是否应播（回前台据此恢复；花园 tab 可见时才为 true）。
  bool _ambientShouldPlayBeforeBackground = false;

  /// 暂停前许愿树音是否应播（C137；回前台据此恢复；停在许愿树页时才为 true）。
  bool _wishAmbientShouldPlayBeforeBackground = false;

  /// [isSuspendedForBackground]（测试可见性）。
  @visibleForTesting
  bool get isSuspendedForBackground => _suspendedForBackground;

  /// [_bgmPlaying]（测试可见性）。
  @visibleForTesting
  bool get bgmPlaying => _bgmPlaying;

  /// [_ambientShouldPlay]（测试可见性）。
  @visibleForTesting
  bool get ambientShouldPlay => _ambientShouldPlay;

  /// 氛围音**起播请求**累计次数（测试可见性，F138 新增）。
  ///
  /// 用途：断言「花园页没有在后台持续补播」。生产路径的每一次
  /// [playGardenAmbient]（进入花园首播 + 每 `kGardenAmbientIntervalSeconds` 秒的
  /// 定时补播）都会让本计数 +1；它**不受开关状态 / 起播成败影响**（在入口处递增），
  /// 因此是「页面认为自己可见」最直接、最不受 stop / applySettings 时序干扰的观测点。
  /// ⚠️ 只增不减；与其它跨用例状态一样由 [resetForTest] 复位。
  @visibleForTesting
  int get gardenAmbientPlayCalls => _gardenAmbientPlayCalls;

  int _gardenAmbientPlayCalls = 0;

  /// [_ambientPlaying]（测试可见性）：氛围音**加载/起播窗口**标记（**非**稳态在播）。
  ///
  /// D1 回归护栏据此断言：起播流程返回后本标记必须已复位为 false（否则再次起播会被
  /// `skip: _ambientPlaying` 静默吞掉，正是「首进花园不响」的机制）。
  @visibleForTesting
  bool get ambientPlaying => _ambientPlaying;

  /// 氛围音代际计数（F71 v3，测试可见性）：每次 [stopGardenAmbient] 递增。
  int get ambientGeneration => _ambientGeneration;

  /// 氛围音「应然」状态（F67）：花园 tab 可见且设置开启 → true。
  ///
  /// 背景（玄参 2026-10-04 真机反馈）：养护音效在共享 iOS 音频会话上启动时，
  /// ambient 播放器被 just_audio 打断处理暂停，原逻辑**无人续播**——最长静默到
  /// 下一个 30s 定时点、会话激活混乱时甚至一直静默。自愈监听（[_attachAmbientHeal]）
  /// 依本标记判定「应播而未播」即续播。
  bool _ambientShouldPlay = false;

  /// 主动重载窗口守卫：[_playGardenAmbient] 内部的 stop/setAsset/seek 本身会触发
  /// 播放器状态流事件，此窗口内一律忽略（否则自愈会把自己的主动 stop 误判为「被打断」）。
  bool _ambientReloading = false;

  /// **重入闸门**（D1-v3，玄参 2026-10-07 真机/护栏双证）：[_playGardenAmbient] 是否
  /// 正在跑。⚠️ 必须**在函数入口同步置位**（不能等第一个 await 之后）——
  /// [_ambientPlaying] 只在拿到播放器后才置位，那时两个并发流程已经都能穿过
  /// [playGardenAmbientAndWait] 的 `skip: _ambientPlaying` 检查。
  ///
  /// 典型触发：`applySettings` 的「迟到补播」在 4ms 内被调用两次（外壳 initState 的
  /// 首调+ provider 变更监听），两次都判定 `lateRepay=true`（第一次是 `unawaited`，
  /// [_ambientRunning] 尚未来得及翻 true）→ 两个流程并发操作**同一个** `_ambientPlayer`
  /// → 第二个流程的 `player.stop()`（`_setPlatformActive(false)`）打断第一个流程正在
  /// 进行的 `setAsset`（`_setPlatformActive(true)`）→ just_audio 检测到 activation 序列
  /// 被覆盖，`checkInterruption` 抛 `PlatformException(abort, Loading interrupted)`
  /// （`just_audio.dart:1331`）→ 首播彻底失败、只能等 30s 定时器。
  bool _ambientStarting = false;

  /// 起播闸门 [_ambientStarting] 的**置位时刻**（F133 僵尸门兜底）。
  ///
  /// 🔴 玄参 2026-10-19 iPad 13 真机日志：`setAsset` 被打断后**永不返回** → [_playGardenAmbientGuarded]
  /// 卡在 `try` 内 → `finally` 永不执行 → 闸门永久 `true`，之后每次补播都被自己的闸门挡掉
  /// （日志每 30s 一条 `skip: _ambientStarting`，直到杀 App 才恢复）。
  /// 故记录置位时刻：[_playGardenAmbient] 见到「已持有且超时」时强制复位（见 [kAmbientStartGateStuckMs]）。
  DateTime? _ambientStartingSince;

  /// 氛围音**代际**计数（F71 v3，玄参 2026-10-07「切 tab 后音乐停一下又继续」）：
  /// 每次 [stopGardenAmbient] 递增；[_playGardenAmbient] 在每个 await 间隙后校验，
  /// 被 stop 过的在途加载/启动一律作废（竞态修复，见该函数注释）。
  int _ambientGeneration = 0;

  /// 自愈节流：防止「续播后又被同一段音效打断」时高频反复重启。
  DateTime _lastAmbientHealAt = DateTime.fromMillisecondsSinceEpoch(0);

  /// 氛围音播放器状态订阅（自愈监听），[dispose] 时取消。
  StreamSubscription<PlayerState>? _ambientStateSub;

  /// 音频会话**是否已配置成功**（D1-v2 根因修复的幂等守卫；F116-C）。
  ///
  /// ⚠️ 只在**成功**后置 true；失败保持 false → 下次调用会重新尝试（原实现把置位写在
  /// `try` **之前**，一次冷启动失败 = 本进程此后所有播放都可能「哑起播」且永不重试，
  /// 而「会话未声明 → 冷启动首次 `play()` 卡 ready 不渲染」正是 F86 的真机根因）。
  bool _sessionConfigured = false;

  /// **正在进行中**的会话配置（null = 无在途）——仅用于让**并发**调用共享同一次配置。
  ///
  /// ⚠️ **为什么「已完成」用布尔、而不是把这个 Future 当最终状态留着**（F116 收尾实测）：
  /// 把已完成的 Future 长期留在字段里，会让**后续**调用直接 `await` 一个属于**旧 Zone**
  /// 的已完成 Future——监听回调按 Future **创建时**的 Zone 排进微任务队列，而那个 Zone
  /// 在 `flutter_test` 里每个 `testWidgets` 一个 FakeAsync Zone（本单例 [instance] 跨用例
  /// 复用），早已销毁 → 回调永不执行 → **整个 `_sfx` 永久挂起**（实测：同文件第 2/3 个
  /// 用例音效零加载、`setAsset` 一次未发生）。改用「在途共享 Future + 完成即清空」后，
  /// 已完成路径现场生成新 Future（Zone 安全），而并发语义（共享同一次配置）与
  /// 「失败可重试」语义**完全保留**。
  Future<void>? _sessionConfigFuture;

  // ── SFX ducking（A 项，玄参 2026-10-07「音效打断背景音；背景音正常播放，或降低音量」）──
  //
  // 与「背景类播放器 handleInterruptions:false」互补：即便仍被 SFX 竞争/打断，也先**压低**
  // 氛围音而非静音，SFX 播完（或 [kSfxDuckMaxMs] 兜底超时）再恢复。仅作用于花园氛围音。

  /// duck 起始时的氛围音代际（恢复前校验，避免复活已 stop 的氛围音，F70/F71/F81 不回归）。
  int _duckAmbientGeneration = 0;

  /// ducking 恢复兜底定时器（防监听不到 SFX `completed` 导致音量被永久压低）。
  Timer? _duckRestoreTimer;

  /// SFX 播放器「播完」监听（用于及时解除 ducking；恢复后解绑）。
  StreamSubscription<PlayerState>? _sfxDuckSub;

  // ── 首进失败的有界重试（玄参 2026-10-07 真机复测「首进花园仍不响」）──

  /// 氛围音起播**失败**后的有界重试定时器（成功 / 放弃 / stop / dispose 时取消）。
  Timer? _ambientRetryTimer;

  /// 已触发的失败重试次数（成功起播 / stop / dispose 复位）。
  int _ambientRetryCount = 0;

  // ── 许愿树页专属背景音（C137 建立，C138 对齐花园时序）─────────────────────────
  //
  // 需求原文：「给许愿树页面接入背景音效……播放一次然后停 30s，然后再播放。仅在许愿树
  // 这个界面播放，其他界面不播放。」
  //
  // C138 实测花园真实口径：`garden_page._syncAmbientTimer()` 用 `Timer.periodic(30s)`
  // 每 [kGardenAmbientIntervalSeconds] 秒**触发一次起播**，播放器 LoopMode.off、曲长约
  // 10s ⇒ 实际是「响 10s + 静默约 20s」，两次起播间隔恒 30s。
  // 许愿树原是「播完再静默 30s」（一轮约 40s），比花园慢约 10s。今对齐：仍用
  // 「播放完成事件 → 等待剩余周期 → 再播」的顺序协程（不是 Timer.periodic，代际 /
  // 后台 / 意图 / 幂等四重防护全部保留），但等待 = 30s − 本轮曲长占时 ⇒ 起播同花园 30s。

  /// 许愿树音的**代际**计数器：每次 [stopWishTreeAmbient] / [dispose] / [resetForTest]
  /// 递增。循环协程在每个 `await` 间隙后校验代际，过期即让位退出——
  /// 防「已被 stop 却又被静默间隔 / 平台事件唤醒继续播」。
  int _wishAmbientGeneration = 0;

  /// 「页内应播」**意图**标记（与花园的 [_ambientShouldPlay] 同构）。
  ///
  /// 语义 = 页面认为自己可见且要播（[startWishTreeAmbient] 记 true，
  /// [stopWishTreeAmbient] 记 false）。它**不受** [_bgmOn] 影响：设置关 BGM 时只停播、
  /// 不清意图（`keepIntent`），这样重新打开「背景音乐」时 [applySettings] 能补播。
  bool _wishAmbientShouldPlay = false;

  /// 循环协程**是否正在跑**（幂等闸门 + [applySettings] 的补播判据）。
  ///
  /// ⚠️ 这是「**整条 while 循环**在跑」，不是「此刻正在发声」：静默间隔期间它同样为 true
  /// （所以重复调用 [startWishTreeAmbient] 不会叠出第二条循环）。
  bool _wishAmbientLooping = false;

  /// 许愿树音**起播请求**累计次数（测试可见性，口径照 [_gardenAmbientPlayCalls]）。
  ///
  /// 生产路径每一次 [startWishTreeAmbient] 调用都会 +1（**入口处同步递增**，先于任何
  /// `await`），因此不受开关状态 / 起播成败 / 是否被幂等闸门挡下影响，是「页面认为自己
  /// 可见」最直接、最不受时序干扰的观测点。⚠️ 只增不减；由 [resetForTest] 复位。
  @visibleForTesting
  int get wishTreeAmbientPlayCalls => _wishAmbientPlayCalls;

  int _wishAmbientPlayCalls = 0;

  /// [_wishAmbientLooping]（测试可见性）：循环协程是否在跑。
  @visibleForTesting
  bool get wishTreeAmbientLooping => _wishAmbientLooping;

  /// [_wishAmbientShouldPlay]（测试可见性）：「页内应播」意图标记。
  @visibleForTesting
  bool get wishTreeAmbientShouldPlay => _wishAmbientShouldPlay;

  /// 许愿树音代际计数（C137，测试可见性）：每次 `stop` / `dispose` / `resetForTest`
  /// 递增一次。用例据此断言「stop 确实作废了在途流程」，而非只看最终是否安静。
  @visibleForTesting
  int get wishTreeAmbientGeneration => _wishAmbientGeneration;

  /// 许愿树音**静默间隔**（默认 [kWishTreeAmbientGapSeconds] 秒）。
  ///
  /// 单独提成字段只为可测：真实 30s 无法在用例里等，故给 [debugSetWishTreeAmbientGap]
  /// 一个 `@visibleForTesting` 的缩短入口（生产路径**永不**调用它）。
  Duration _wishAmbientGap = const Duration(seconds: kWishTreeAmbientGapSeconds);

  /// 缩短许愿树音的静默间隔（**仅供测试**；用 [resetForTest] 复位回生产值）。
  @visibleForTesting
  void debugSetWishTreeAmbientGap(Duration gap) {
    _wishAmbientGap = gap;
  }

  /// 静默间隔的等待器（[Timer] + [Completer] 而非裸 `Future.delayed`）。
  ///
  /// 为什么要可取消：离开页面（[stopWishTreeAmbient]）必须**立刻**结束等待并退出循环，
  /// 否则①语义上晚 30s 才真正收尾；②`flutter_test` 里残留 Timer 会直接判用例失败
  /// （"A Timer is still pending even after the widget tree was disposed"）。
  Timer? _wishAmbientGapTimer;
  Completer<void>? _wishAmbientGapCompleter;

  /// 「本遍**播完**」的等待器与事件订阅（见 [_awaitWishAmbientCompleted]）。
  Completer<void>? _wishAmbientPlayDone;
  StreamSubscription<ProcessingState>? _wishAmbientDoneSub;

  /// 最近一次 `stop()` 的在途收尾（[startWishTreeAmbient] 起播前会先等它落地）。
  ///
  /// 为什么需要：`AudioPlayer.stop()` 内部要完整走一遍 `_setPlatformActive(false)`
  /// （释放平台播放器 + 重建 idle 播放器，几百 ms 级）。若紧接着 `setAsset` 激活，
  /// just_audio 的 `_activationCount` 会被交叉推进 → 在途加载被判定「被打断」而抛
  /// `PlatformException(abort, Loading interrupted)`，本轮彻底无声。
  /// 真机典型触发：许愿树页里把「背景音乐」关掉又立刻打开。
  Future<void>? _wishAmbientPendingStop;

  /// 应用设置：同步音效开关 / 背景类音频开关。
  ///
  /// ⚠️ 语义（玄参拍板）：[soundOn] **只拦截「专注中收集阳光」提示音**
  /// （`AudioCue.focusCollect`，唯一显式传 `respectSoundSwitch: true` 的调用点）；
  /// 其余所有 SFX（结束倒计时 / 升级 / 结算 / 护眼 / 花园 / 守卫战斗与大招等）
  /// 一律不受它影响，关闭后照常播放。[bgmOn] 只管背景类音频（BGM / 花园氛围音），
  /// 不碰任何 SFX。
  ///
  /// 若关闭 BGM 且正在播放，则立即停止；开启由调用方在 [startBgm] 触发。
  /// 花园氛围音（[_ambientPlayer]）同样受 [_bgmOn] 控制：关闭时立即停止。
  void applySettings({required bool soundOn, required bool bgmOn}) {
    _soundOn = soundOn;
    _bgmOn = bgmOn;
    final bool lateRepay = bgmOn &&
        !_suspendedForBackground &&
        _ambientShouldPlay &&
        !_ambientRunning;
    if (!_bgmOn && _bgmPlaying) {
      unawaited(stopBgm());
    }
    if (!_bgmOn && _ambientRunning) {
      unawaited(stopGardenAmbient(reason: 'bgmOff'));
    }
    // F82-b（玄参 2026-10-07 真机复测「首次进花园仍不响」）：花园页可能在设置**到达之前**
    // 就调用了 [playGardenAmbient]（那时 [_bgmOn] 还是默认 false）——「要播」意图已记为 true
    // 但没发声。设置迟到变 true 时**补一次启动**，否则要等下一个 30s 定时器 / 切 tab 才响。
    // ⚠️ 判据用 [_ambientRunning]（已在运行就不重复补播）——不能用 [_ambientPlaying]（加载
    // 窗口标记，稳态恒 false），否则每次设置同步都会把氛围音**从头重启**（QA 同源②反证）。
    if (lateRepay) {
      unawaited(_playGardenAmbient());
    }
    // C137：许愿树页专属背景音同样受 [_bgmOn] 控制（与花园氛围音**同源**，
    // 因为设置里只有「背景音乐」这一个开关）。
    // · 关：立即停播，但**保留**「页内应播」意图（`keepIntent: true`）——
    //   否则用户只是临时关一下、再打开时本页不会开新 `initState`，就再也补不回来了。
    // · 开：按「迟到补播」口径重启（照抄上面花园 `lateRepay` 的写法与判据形状）。
    if (!_bgmOn && _wishAmbientLooping) {
      stopWishTreeAmbient(reason: 'bgmOff', keepIntent: true);
    }
    final bool wishTreeLateRepay = bgmOn &&
        !_suspendedForBackground &&
        _wishAmbientShouldPlay &&
        !_wishAmbientLooping;
    if (wishTreeLateRepay) {
      unawaited(startWishTreeAmbient());
    }
  }

  /// 由 [factory] 安全构造播放器：构造失败（如无音频后端 / 绑定未初始化）返回 null，
  /// 由调用方静默降级。
  AudioPlayer? _safeCreate(AudioPlayer? Function() factory) {
    try {
      return factory();
    } catch (_) {
      return null; // 构造失败：静默降级，不崩、不刷日志
    }
  }

  /// 构造 SFX 播放器（测试覆盖优先，否则默认工厂）。
  AudioPlayer? _createSfx() =>
      _safeCreate(_playerFactoryOverride ?? _defaultPlayerFactory);

  /// 构造背景类播放器（BGM / 花园氛围音；测试覆盖优先，否则 `handleInterruptions:false`）。
  AudioPlayer? _createBackground() =>
      _safeCreate(_playerFactoryOverride ?? _defaultBackgroundPlayerFactory);

  Future<AudioPlayer?> get _sfx async {
    await _ensureAudioSessionConfigured(); // D1-v2：任何播放器首次使用前先声明音频会话
    _sfxPlayer ??= _createSfx();
    await _clearStaleAssetCacheOnce();
    return _sfxPlayer;
  }

  Future<AudioPlayer?> get _bgm async {
    await _ensureAudioSessionConfigured(); // D1-v2
    _bgmPlayer ??= _createBackground();
    await _clearStaleAssetCacheOnce();
    return _bgmPlayer;
  }

  Future<AudioPlayer?> get _ambient async {
    await _ensureAudioSessionConfigured(); // D1-v2：冷启动首次氛围音卡 ready 的根因修复
    _ambientPlayer ??= _createBackground();
    await _clearStaleAssetCacheOnce();
    return _ambientPlayer;
  }

  /// 取许愿树音播放器（懒加载，C137）。
  ///
  /// 走与 [_ambient] **完全相同**的三步（会话声明 → 构造 → 清陈旧资产缓存），但落在
  /// **另一个字段** [_wishAmbientPlayer] 上——两个 `AudioPlayer` 各自持有独立的平台
  /// 播放器，故互不覆盖 `setAsset`、互不 `stop()`。
  Future<AudioPlayer?> get _wishAmbient async {
    await _ensureAudioSessionConfigured(); // D1-v2：冷启动首次播放卡 ready 的根因修复
    _wishAmbientPlayer ??= _createBackground(); // 背景类：handleInterruptions:false
    await _clearStaleAssetCacheOnce();
    return _wishAmbientPlayer;
  }

  /// 资产拷贝缓存**是否已清过**（一次即可；失败也置 true——清不掉只是可能命中陈旧拷贝，
  /// 不是致命故障，沿用既有「一次即可、失败静默」口径，避免反复删目录）。
  static bool _assetCacheCleared = false;

  /// **正在进行中**的清理（null = 无在途）——仅用于让**并发**调用等待同一次清理。
  ///
  /// ⚠️ 为什么需要「在途共享」（F116 修）：`bool` 版「先置位、再清」会让**并发**的两路
  /// SFX 产生顺序竞态——A 置位后开始删目录（慢），B 见已置位直接跳过并 `setAsset` 拷入新
  /// 文件，A 的删除**随后**落地 → 把 B 刚拷的资产删掉 → iOS AudioFileStream 报 −11849
  /// → 被静默 catch 吞 → **无声无日志**（与 F77 同款症状，只是触发路径不同）。改成
  /// 「在途共享」后，B 会**等 A 删完再拷**。
  ///
  /// ⚠️ 与 [_sessionConfigFuture] 同理：**已完成**状态由 [_assetCacheCleared] 布尔承载，
  /// 绝不把这个已完成的 Future 留在字段里给后续调用 `await`（跨 Zone → 回调永不执行）。
  static Future<void>? _assetCacheClearFuture;

  /// 每次冷启动清理一次 just_audio 的资产拷贝缓存（tmp/just_audio_cache）。
  ///
  /// ⚠️ F77 二层根因（just_audio 0.9.46 实证）：`setAsset` 会把 bundle 资产**拷贝**
  /// 到 tmp 缓存并**只按路径判缓存、不校验内容**——App 更新后同名素材换了内容，
  /// 仍会命中陈旧拷贝永不生效（初版 1.04s 的 collect_reward.mp3 命中缓存 → iOS
  /// AudioFileStream 报 -11849 → 被静默 catch 吞 → 无声无日志）。iOS/Android 的
  /// tmp 在 App 更新后不保证清空 → 冷启动清一次，保证素材永远取自当前包；
  /// 缓存拷贝是懒加载按需进行，开销可忽略。
  Future<void> _clearStaleAssetCacheOnce() => _assetCacheCleared
      ? Future<void>.value() // 已完成：现场生成新 Future（**绝不**复用旧的已完成 Future）
      : (_assetCacheClearFuture ??= _doClearAssetCache());

  /// [AudioPlayer.clearAssetCache] 的实际执行体（在途共享 Future 的目标）。
  ///
  /// 清缓存失败**不作废缓存**（与「会话配置失败」不同）：清不掉只是可能命中陈旧拷贝，
  /// 不是致命故障，沿用既有的「一次即可、失败静默」口径，避免反复删目录。
  static Future<void> _doClearAssetCache() async {
    try {
      await AudioPlayer.clearAssetCache();
    } catch (_) {
      // headless 测试环境无 path_provider 插件：静默降级。
    } finally {
      // 在途标记用完即清：后续调用走 [_assetCacheCleared] 短路（**不在**字段里留已完成
      // Future——那会让跨 Zone 的后续调用永远等不到回调）。
      _assetCacheCleared = true;
      _assetCacheClearFuture = null;
    }
  }

  /// 播放一次性音效（fire-and-forget，非阻塞）。
  ///
  /// 默认**不受** [_soundOn] 影响；仅当 [respectSoundSwitch] 为 true 时（当前只有
  /// 「专注中收集阳光」`AudioCue.focusCollect` 一个调用点）才在音效开关关闭时静默跳过。
  /// 内部异步加载与播放，任何失败均静默忽略。
  /// [volume] ∈ [0,1]，默认 1.0（B13.7：击中音效降到 0.25，「稍微有个声音
  /// 能听见就行」——玄参原话）。
  /// ⚠️ 多路并发时的胜负由 [_sfxGeneration] 决定（F116：**后发起者赢**，先发起者过期即让位）。
  void playSfx(
    AudioCue cue, {
    double volume = 1.0,
    bool respectSoundSwitch = false,
  }) =>
      playSfxPaths(
        <String>[cue.assetPath],
        volume: volume,
        respectSoundSwitch: respectSoundSwitch,
      );

  /// 播放一次性音效，**按 [paths] 顺序依次回退**（fire-and-forget，非阻塞）。
  ///
  /// 用于「物种专属 → 通用兜底」这类多候选场景（成长过渡音，口径 C59；候选由
  /// `growSfxAssetCandidates` 生成）：前一个候选资源缺失 / 加载失败 → 试下一个；
  /// 全部失败 → 静默（与「素材缺失」的既有降级口径一致：不崩、不刷日志）。
  /// 默认**不受** [_soundOn] 影响；仅 [respectSoundSwitch]=true 时受控（见 [playSfx]）。
  /// [paths] 为空直接返回。
  ///
  /// ⚠️ **F116（玄参 2026-10-13）**：SFX 只有一个共享播放器，两路请求**相距极近**地发起时
  /// （真机事故：手动结束 → 结算页 `focus_settle` 与护眼卡 `eyecare`）会互相 `stop()`。
  /// 由 [_sfxGeneration] 保证「**后发起者赢**；先发起者过期即让位，**绝不回头停别人**」。
  void playSfxPaths(
    List<String> paths, {
    double volume = 1.0,
    bool respectSoundSwitch = false,
  }) {
    if ((respectSoundSwitch && !_soundOn) || paths.isEmpty) return;
    unawaited(_playSfxPaths(paths, volume: volume));
  }

  /// 播放单支音效（**叠加池通道**，fire-and-forget）。
  ///
  /// 与 [playSfxPaths] 的「后起掐先播」单播放器互斥语义不同：本入口直接复用
  /// [playSfxOverlap] 的 4 槽池（[kSfxOverlapPoolSize]，F203），起播前只停
  /// **自己那一槽**，不碰正在播的其它音效。给「两段演出重叠」场景使用：
  /// cast 音轨仍走单播放器，2s 后 fx 音轨走本入口 ⇒ fx 不掐断未播完的 cast。
  /// 默认不受 [_soundOn] 影响（与叠加池现有口径一致）；失败静默降级。
  void playSfxPathsOverlap(String path, {double volume = 1.0}) {
    unawaited(_playSfxOverlap(path, volume: volume));
  }

  // ── SFX 叠加池（F203；玄参 2026-11-14 真机反馈）───────────────────────────
  //
  // 🔴 症状：战斗里快速连点阳光胶囊时，发射 / 击中 / 宝箱落地 / 开箱音效**全部
  // 消失**，只剩战斗底噪（小怪跑步声）。根因 = 战斗 4 个 cue 全走 [playSfxPaths]
  // 的**单共享 SFX 播放器**：每支起播前 `player.stop()` 掐掉上一支（F116「后到者
  // 赢」是给长配音互斥设计的），连点时 `setAsset` 反复被下一支的 `stop()` 打断 →
  // [loadAssetBounded] 超时 → 该候选判失败 → 两轮重试全败 → 静默；宝箱落地 /
  // 开箱也被高频攻击 / 击中音效掐住。
  //
  // 修法 = **小播放器池**：4 个独立槽，每支音效占一槽独立 load+play，**互不
  // stop 别人** ⇒ 短音效可自然叠加（发射 + 击中几乎同时出现是产品直觉）。
  // 挑槽：优先「空闲」槽；全忙按游标轮换（掐掉的是上一支 3.2s 资产的静音
  // 尾巴，无感知）。setAsset 超时的槽直接重建（F133 同款纪律：卡在 loading 的
  // 播放器会一直占着共享音频会话）。
  //
  // ⚠️ 长配音（护眼 / 结算 / 升级）仍走原 [playSfxPaths] 单播放器互斥通道——
  // F116 的「后到者赢」语义在那里仍然正确，零回归。

  /// 叠加池槽位数。战斗音效最密时 = 发射 + 击中 + 落地同时 ≈ 3 支，4 槽留余量。
  static const int kSfxOverlapPoolSize = 4;

  /// 叠加池（懒建到 [kSfxOverlapPoolSize] 个；每槽独立播放器）。
  final List<AudioPlayer?> _sfxPool = <AudioPlayer?>[];

  /// 全忙时的轮换游标。
  int _sfxPoolCursor = 0;

  /// 叠加池每槽「占用中」标记（与 [_sfxPool] 一一对应，[kSfxOverlapPoolSize] 槽）。
  ///
  /// 🔴 并发连点根因修复（F203 二次修复）：挑槽 → 占位必须在**同一次同步执行**内完成
  /// （下一个 `await` 之前），否则多支协程会同时挑中同一槽并互相 `stop()` 打断在途
  /// `setAsset`。每支起播在 `try/finally` 中复位，异常 / 提前 return 也不留僵尸占用。
  final List<bool> _sfxPoolReserved = List<bool>.filled(
    kSfxOverlapPoolSize,
    false,
    growable: true,
  );

  /// 叠加池每槽已通过 `setAsset` 加载的资产路径（null = 未加载 / 槽已重建）。
  ///
  /// 同路径再次起播时**跳过** `setAsset`，直接 `seek(0)` → `setVolume` → `play()`，
  /// 从源头消除「`stop()` 打断在途 `setAsset` → 等满 5s 超时 → 重建槽」的静默循环。
  /// 槽重建时同步置 null（见 [_rebuildSfxPoolSlot]）。
  final List<String?> _sfxPoolLoadedPath = List<String?>.filled(
    kSfxOverlapPoolSize,
    null,
    growable: true,
  );

  /// 播放一次性音效（**可叠加池通道**，fire-and-forget；F203）。
  ///
  /// 与 [playSfx] 的区别：不共享单播放器、**不打断**任何在播音效——供战斗
  /// 高频短音效（发射 / 击中 / 宝箱落地 / 开箱）使用；连点时每支都能完整出声。
  /// 默认**不受** [_soundOn] 影响（守卫战斗 / 宝箱音效关闭音效开关后照常播放）；
  /// 音量语义与 [playSfx] 一致；失败静默降级。
  void playSfxOverlap(
    AudioCue cue, {
    double volume = 1.0,
    bool respectSoundSwitch = false,
  }) {
    if (respectSoundSwitch && !_soundOn) return;
    unawaited(_playSfxOverlap(cue.assetPath, volume: volume));
  }

  /// 【纯函数】叠加池**挑槽策略**（可 headless 单测；F203）。
  ///
  /// [busy] = 每槽「正在被占用」表（playing 或卡在 loading/buffering 都算忙）；
  /// [cursor] = 当前轮换游标。返回槽位下标。
  /// 规则：① 优先**空闲**槽（取第一个，FIFO 公平）；② 全忙按游标轮换
  /// （掐掉的是上一支资产的静音尾巴 / 最旧的占用，无感知）。
  @visibleForTesting
  static int pickSfxPoolSlot({required List<bool> busy, required int cursor}) {
    for (int i = 0; i < busy.length; i++) {
      if (!busy[i]) return i;
    }
    return cursor % busy.length;
  }

  /// [playSfxOverlap] 的实现体。返回实际使用的槽位下标（测试断言用）。
  @visibleForTesting
  Future<int> playSfxOverlapForTest(String path, {double volume = 1.0}) =>
      _playSfxOverlap(path, volume: volume);

  Future<int> _playSfxOverlap(String path, {double volume = 1.0}) async {
    // 懒建槽位（构造可能失败 → null 槽，静默降级）。
    await _ensureAudioSessionConfigured();
    while (_sfxPool.length < kSfxOverlapPoolSize) {
      _sfxPool.add(_createSfx());
    }
    // 挑槽：优先「空闲」（未在播、未卡在加载、且未被另一路并发占位）；
    // 全忙按游标轮换（并推进游标）。把 [_sfxPoolReserved] 计入 busy 是连点修复关键：
    // 同步占位后，后到的并发协程会看到该槽已忙，落到另一个槽。
    final List<bool> busy = <bool>[
      for (int i = 0; i < _sfxPool.length; i++)
        _sfxPoolReserved[i] ||
            _sfxPool[i] == null ||
            _sfxPool[i]!.playing ||
            _sfxPool[i]!.processingState == ProcessingState.loading ||
            _sfxPool[i]!.processingState == ProcessingState.buffering,
    ];
    final bool hasFreeSlot = busy.contains(false);
    final int idx = pickSfxPoolSlot(busy: busy, cursor: _sfxPoolCursor);
    if (!hasFreeSlot) {
      _sfxPoolCursor++;
    }
    // 🔴 同步占位：必须在下面第一个 `await` 前完成。Dart 单线程事件循环下，同一轮
    // 微任务里并发的两路调用据此看到彼此的占用，落到不同槽——不再互相 stop 掐断。
    _sfxPoolReserved[idx] = true;
    try {
      final AudioPlayer? player = _sfxPool[idx];
      if (player == null) return idx; // 播放器构造失败：静默降级
      // 与单播放器通道同款：SFX 起手压低花园氛围音（ducking），播完恢复。
      final bool ducked = _duckAmbientForSfx();
      if (ducked) _armDuckRestore(player);
      await player.stop();
      // 🔴 同路径跳过 setAsset：stop() 只复位播放位置、不清空已加载资产，直接
      // seek(0)→play() 即可。避免高频连点反复 setAsset 被下一支 stop 打断、
      // 等满 kAmbientSetAssetTimeoutMs 后重建槽（= 连点期间全场静默的根因）。
      if (_sfxPoolLoadedPath[idx] != path) {
        // F133 同款有界加载：setAsset 被 stop 打断会永不返回，超时即丢弃本槽
        // （重建播放器，防卡 loading 的槽逐渐占满整池）。
        if (!await loadAssetBounded(() => player.setAsset(path))) {
          await _rebuildSfxPoolSlot(idx);
          return idx;
        }
        _sfxPoolLoadedPath[idx] = path;
      }
      await player.seek(Duration.zero);
      await player.setVolume(volume.clamp(0.0, 1.0));
      // 绝不 await play()（D1：会挂到整段播完）。
      unawaited(player.play());
    } catch (_) {
      // 该槽播放失败：静默（不重试——池模式下下一支自然补位）。
    } finally {
      // 🔴 无论成功 / 失败 / 提前 return，都释放占位（字段维护约定）。
      _sfxPoolReserved[idx] = false;
    }
    return idx;
  }

  /// 重建一个池槽（setAsset 卡死 / 构造失败后的自愈）。
  Future<void> _rebuildSfxPoolSlot(int idx) async {
    if (idx < 0 || idx >= _sfxPool.length) return;
    final AudioPlayer? old = _sfxPool[idx];
    _sfxPool[idx] = _createSfx();
    // 🔴 新播放器没有任何已加载资产：同步清空路径缓存，否则下一支同路径会被
    // 误判为「已加载」而跳过 setAsset → 静默无声（字段维护约定）。
    _sfxPoolLoadedPath[idx] = null;
    unawaited(_disposeQuietly(old));
  }

  Future<void> _playSfxPaths(List<String> paths, {double volume = 1.0}) async {
    // F116 排号：**同步**递增（先于本函数内一切 `await`）→ 后发起者号更大，天然「后到者赢」。
    final int gen = ++_sfxGeneration;
    // 本次请求是否已过期（已有更新的请求发起过）——过期一律让位，**绝不**再碰播放器。
    bool stale() => gen != _sfxGeneration;
    final AudioPlayer? player = await _sfx;
    if (player == null) return; // 播放器构造失败：静默降级
    // 🔴 F116 核心（真机事故点）：`_sfx` 首次要连做三步平台调用（配会话 / 建播放器 / 清资产
    // 缓存，几百 ms 级）。若在这期间有更新的 SFX **抢先起播**，本协程醒来后**必须让位**——
    // 否则下面那句 `player.stop()` 会把对方刚起播的音频掐断（= 护眼卡「有动画没声音」）。
    if (stale()) {
      return;
    }
    // A 项（玄参 2026-10-07）：播放 SFX 前把花园氛围音**压低**（ducking），播完恢复；
    // 与「背景类播放器 handleInterruptions:false」双管齐下，避免「背景音断掉、重头开始」。
    // ⚠️ 仅当确实压低了氛围音才挂「恢复」定时器/监听：否则会凭空留下一个 5s 的兜底
    // Timer（widget 测试会因「Tree disposed 后仍有 pending timer」被判失败，真机也纯属浪费）。
    final bool ducked = _duckAmbientForSfx();
    if (ducked) _armDuckRestore(player);
    // 真机修复（玄参 2026-09-30 反馈「离席回来欢迎音无声」）：app 刚从后台恢复时
    // 音频会话可能尚未就绪，首次播放被系统静默吞掉 → 整轮延迟 600ms 重试一次。
    // 外层 = 重试轮次；内层 = 候选回退（C59：物种专属 → 通用兜底）。
    for (int round = 0; round < 2; round++) {
      if (round > 0) {
        if (stale()) {
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 600));
        if (stale()) {
          return;
        }
      }
      for (final String path in paths) {
        if (stale()) {
          return;
        }
        try {
          // 每个 `await` 之后都重新比对代际：中途被更新的请求超越 → 立刻让位退出，
          // 既不把对方掐断，也不白播（F116）。
          await player.stop();
          if (stale()) {
            return;
          }
          // F133：同款**有界加载**——SFX 与氛围音共患同一个 just_audio 缺陷（`setAsset` 在
          // 「加载途中被 `stop()`」时永不返回）。SFX 侧虽不致命（代际闸门让后来者赢），
          // 但卡住的协程会一直占着**同一个**共享 SFX 播放器，后续每次 `player.stop()` 都可能
          // 跟着挂住 → 音效整体永久哑。超时即当该候选失败，试下一个。
          if (!await loadAssetBounded(() => player.setAsset(path))) {
            continue;
          }
          if (stale()) {
            return;
          }
          await player.seek(Duration.zero);
          if (stale()) {
            return;
          }
          // B13.7：每路 SFX 可带音量（击中音效 0.25 —— 玄参「声音有点大，
          // 稍微有个声音能听见就行」）；播完不恢复 1.0，每次播放都显式设。
          await player.setVolume(volume.clamp(0.0, 1.0));
          if (stale()) {
            return;
          }
          // D1 同款（玄参 2026-10-07 真机日志锁定）：**绝不 await `player.play()`**——
          // just_audio 0.9.46 的 `play()` 返回的 Future 只在 pause / stop / 播完时才完成，
          // `await` 它会挂到**整段播完**（护眼配音 63.97s 就挂 64 秒）。改为「发起播放
          // （不 await）」+ **有限轮询**判定是否真的起播（[_pollPlaybackStarted]，
          // 正常起播时**首次检查即命中、零延迟**；未起播才轮到 20ms × ≤10 的轮询）。
          unawaited(player.play());
          final bool started = await _pollPlaybackStarted(player);
          if (stale()) {
            return;
          }
          if (started) return; // 确已起播 → 成功返回（F116-C：不再「发起即认为成功」）
        } catch (_) {
          // 该候选缺失 / 播放启动失败：试下一个候选（本轮全碰壁则下一轮再试一遍）。
        }
      }
    }
  }

  /// 花园氛围音**此刻确实在出声**？——ducking 的前置判据。
  ///
  /// ⚠️ 不能用 [_ambientPlaying]：后者只是 [_playGardenAmbient] 的**加载窗口**标记
  /// （起播前置 true → `finally` 立即 false），**稳态恒为 false** → 若拿它当前置，
  /// ducking 与恢复在稳态**永不触发**（QA 2026-10-07 独立反证实证，见 F83）。改用真实
  /// 播放器的 [AudioPlayer.playing]——just_audio `play()` 会**乐观置 true**
  /// （`lib/just_audio.dart` `_playingSubject.add(true)`），测试假平台下同样成立。
  bool get _ambientAudible {
    final AudioPlayer? amb = _ambientPlayer;
    return amb != null && amb.playing && _ambientShouldPlay && _bgmOn;
  }

  /// 花园氛围音**已在运行**？（加载窗口内，或播放器正在播）——用于 [applySettings] 的
  /// 「是否需要停 / 是否需要补播」判定，**不掺杂 [_bgmOn]**（关 BGM 那一瞬 [_bgmOn] 已是
  /// false，仍需据此把在播的氛围音停掉；QA 2026-10-07 同源缺陷反证）。
  bool get _ambientRunning =>
      _ambientPlaying || (_ambientPlayer?.playing ?? false);

  /// SFX 开始 → 把**花园氛围音**压到 [kSfxDuckAmbientVolume]（A 项 ducking）。
  ///
  /// 仅在氛围音确实在播（[_ambientAudible]）时压低；**已在压低态则不重复 setVolume**
  /// （连续多次 SFX 只压低一次、不堆叠）。记录当时的代际，供恢复时校验（不复活已停的氛围音）。
  ///
  /// 返回 `true` 表示**处于压低态**（调用方据此决定是否挂恢复逻辑）。
  bool _duckAmbientForSfx() {
    if (_ambientDucked) {
      return true; // 已在压低态：不重复压低
    }
    if (!_ambientAudible) {
      return false;
    }
    _ambientDucked = true;
    _duckAmbientGeneration = _ambientGeneration;
    unawaited(_ambientPlayer!.setVolume(kSfxDuckAmbientVolume));
    return true;
  }

  /// 挂「SFX 播完 → 解除 ducking」监听 + 兜底定时器（二者取先到者）。
  void _armDuckRestore(AudioPlayer sfx) {
    _duckRestoreTimer?.cancel();
    _duckRestoreTimer = Timer(
      const Duration(milliseconds: kSfxDuckMaxMs),
      _restoreAmbientVolume,
    );
    unawaited(_sfxDuckSub?.cancel());
    // D2 修复（玄参 2026-10-07 真机日志锁定）：只在 processingState **真正跃迁到 completed**
    // 时才恢复。**比单纯 `.skip(1)` 更强**——D2 护栏测试 D2-① 实证 `.skip(1)` 不够：
    //  ① `playerStateStream` 是 BehaviorSubject（`just_audio.dart:125` `_playerStateSubject =
    //     BehaviorSubject<PlayerState>()`；`:452` `playerStateStream => _playerStateSubject.stream`）
    //     → 订阅瞬间**重放当前值**；若 SFX 播放器此刻已是 completed（上一支 SFX 播完的残留态），
    //     `.skip(1)` 能挡掉这一次重放。
    //  ② 但本方法随后由 [_playSfxPaths] 立即 `player.stop()`，而 just_audio 的 `stop()` 只
    //     `_playingSubject.add(false)`（`just_audio.dart:1023`）**不改 processingState**
    //     → 组合出的新 playerState 仍是 `(playing=false, completed)`（且与上一个 distinct）
    //     → 还是被 `.where(completed)` 命中 → 依旧秒恢复（本护栏测试实测：arm 后 1ms 即 restore）。
    // 故改为「**非 completed → completed 的跃迁**」判定：以订阅瞬间的 processingState 为前值
    // （`processingState` 与 `playerStateStream` 同源 playEvent，二者一致），只在真正跨入
    // completed 时才恢复——老 / 残留的 completed 一律不触发。
    ProcessingState prev = sfx.processingState;
    _sfxDuckSub = sfx.playerStateStream.listen((PlayerState s) {
      final ProcessingState now = s.processingState;
      final bool wasCompleted = prev == ProcessingState.completed;
      prev = now;
      if (!wasCompleted && now == ProcessingState.completed) {
        _restoreAmbientVolume(); // 本次 SFX 真正播完（新跃迁）→ 才恢复
      }
    });
  }

  /// 解除 ducking：恢复花园氛围音音量（幂等）。
  ///
  /// ⚠️ 恢复侧与 duck 侧**同一判据**（[_ambientAudible]）——否则一旦 duck 修好触发，恢复侧
  /// 仍因旧判据不成立而**永不恢复** → 氛围音音量被永久卡在 0.35（QA 2026-10-07 提醒）。
  /// ⚠️ 仅在氛围音**仍应播且代际未变**时恢复——决不在其已被 [stopGardenAmbient] 停掉后
  /// 去碰它（F70/F71/F81 约束：不得复活已停的氛围音）。
  void _restoreAmbientVolume() {
    _duckRestoreTimer?.cancel();
    _duckRestoreTimer = null;
    unawaited(_sfxDuckSub?.cancel());
    _sfxDuckSub = null;
    if (!_ambientDucked) {
      return; // 从未压低：无需恢复
    }
    _ambientDucked = false;
    if (_duckAmbientGeneration != _ambientGeneration) {
      return;
    }
    if (!_ambientAudible) {
      return;
    }
    unawaited(_ambientPlayer!.setVolume(1.0));
  }

  /// 循环播放背景音乐（focus_loop.mp3）。资源缺失静默跳过。
  ///
  /// 后台挂起（[_suspendedForBackground]）期间一律跳过（F70 闸门）；**play() 前
  /// 二次复查**（F70 v2，玄参 2026-10-05 复测「锁屏/退后台仍会响」）：setAsset/seek
  /// 是几百 ms 的异步间隙，期间可能刚好退后台——若只查入口一次，在途加载会在
  /// 后台把音乐拉起。
  Future<void> startBgm() async {
    if (!_bgmOn || _bgmPlaying || _suspendedForBackground) return;
    final AudioPlayer? player = await _bgm;
    if (player == null) return; // 播放器构造失败：静默降级
    try {
      await player.setAsset('assets/audio/bgm/focus_loop.mp3');
      await player.setLoopMode(LoopMode.one);
      await player.seek(Duration.zero);
      if (_suspendedForBackground) {
        await player.stop(); // 加载间隙已退后台：绝不发声
        return;
      }
      await player.play();
      _bgmPlaying = true;
    } catch (_) {
      // 资源缺失：静默降级。
    }
  }

  /// 停止背景音乐（保留播放器，便于下次 [startBgm] 复用）。
  Future<void> stopBgm() async {
    _bgmPlaying = false;
    if (_bgmPlayer == null) return;
    try {
      await _bgmPlayer!.stop();
      await _bgmPlayer!.seek(Duration.zero);
    } catch (_) {
      // 静默降级。
    }
  }

  // ── 花园守卫 · 战斗背景音（B13.6，玄参 2026-11-11 交付 guard_attack.mp3）──────

  /// 战斗背景音播放器（**独立第四播放器**：与专注 BGM / 花园氛围音互不打断——
  /// 战斗发生在花园 tab 内，氛围音可能同时在播；共享 SFX 播放器会被击中音效
  /// 频繁打断，故战斗底噪必须独占通道）。
  AudioPlayer? _battlePlayer;
  bool _battlePlaying = false;
  bool _battleWasPlayingBeforeBackground = false;

  /// 播放战斗背景音（战斗开始时由 `GuardBattleField` 调用）。
  ///
  /// 🔴 B13.7（玄参重制版交付口径）：**只播放一遍**，不循环（打完自然停，
  /// 战局收场 / dispose 也会显式停）。受「背景音乐」开关（[_bgmOn]）与后台
  /// 挂起闸门约束，口径与 [startBgm] 一致；资源缺失 / 播放器构造失败静默降级。
  Future<void> startGuardBattleBgm() async {
    if (!_bgmOn || _battlePlaying || _suspendedForBackground) return;
    final AudioPlayer? player = await _battle;
    if (player == null) return;
    try {
      await player.setAsset('assets/audio/bgm/guard_attack.mp3');
      await player.setLoopMode(LoopMode.off); // 🔴 B13.7：只播一遍
      // 🔴 B13.15（玄参：跑步声太响）：0.3，见 [kGuardBattleBgmVolume]。
      await player.setVolume(kGuardBattleBgmVolume);
      await player.seek(Duration.zero);
      if (_suspendedForBackground) {
        await player.stop(); // 加载间隙已退后台：绝不发声
        return;
      }
      await player.play();
      _battlePlaying = true;
    } catch (_) {
      // 资源缺失：静默降级。
    }
  }

  /// 停止战斗背景音（战斗结束 / 战场 dispose 时调用；保留播放器便于复用）。
  Future<void> stopGuardBattleBgm() async {
    _battlePlaying = false;
    _battleWasPlayingBeforeBackground = false;
    if (_battlePlayer == null) return;
    try {
      await _battlePlayer!.stop();
      await _battlePlayer!.seek(Duration.zero);
    } catch (_) {
      // 静默降级。
    }
  }

  /// 战斗背景音播放器（懒加载；独立于 BGM / 氛围音 / SFX 三通道）。
  Future<AudioPlayer?> get _battle async {
    await _ensureAudioSessionConfigured();
    _battlePlayer ??= _createBackground();
    await _clearStaleAssetCacheOnce();
    return _battlePlayer;
  }

  /// 纯函数：氛围音是否需要自愈续播（可单测，headless 测试无音频后端无法造真播放器）。
  ///
  /// 被打断（paused / idle，未播完）→ 需要续播；自然播完（completed）→ 不自愈，
  /// 交给花园页 30s 定时器重播。
  static bool ambientNeedsHeal({
    required bool isPlaying,
    required bool completed,
  }) =>
      !isPlaying && !completed;

  /// 给氛围音播放器挂「自愈监听」（幂等：只在首次拿到播放器时挂一次）。
  ///
  /// 花园 tab 可见（[_ambientShouldPlay]）期间，播放器出现「应播而未播」的非自然
  /// 暂停（＝被 SFX 在共享音频会话上打断）→ 节流后从头续播，实现「音效与背景音
  /// 同响、互不打断」的用户口径（F67）。
  void _attachAmbientHeal(AudioPlayer player) {
    _ambientStateSub ??= player.playerStateStream.listen((PlayerState st) {
      if (_ambientReloading || !_ambientShouldPlay || !_bgmOn) return;
      if (!ambientNeedsHeal(
        isPlaying: st.playing,
        completed: st.processingState == ProcessingState.completed,
      )) {
        return; // 正常播放中 / 自然播完：不需要自愈
      }
      final DateTime now = DateTime.now();
      if (now.difference(_lastAmbientHealAt) < const Duration(seconds: 1)) {
        return; // 节流：1s 内不重复重启
      }
      _lastAmbientHealAt = now;
      unawaited(_playGardenAmbient()); // 从头续播
    });
  }

  /// 🔴 **首次播放前必须配置 Android 音频会话**（D1-v2 根因修复，2026-10-07 真机日志实锤）。
  ///
  /// 症状 = 玄参真机反馈「杀掉程序重开、从首页直接进花园 tab，**没有背景音**，约 30s 后才响」。
  /// 真机日志铁证（`/tmp/amb_r5.log` 末次冷启动，两轮逐事件对比）：
  /// ```
  /// ✗ 卡死轮 22:52:36.620  playing=true ready → 之后 29.5 秒【零事件】、永远无 completed
  /// ✓ 正常轮 22:53:06.219  playing=true ready → 22:53:16.536 completed（实播 10.32s）
  /// ```
  /// 即 `play()` 被调用、`playing` 被乐观置 true、`processingState` 到 `ready`，但 ExoPlayer
  /// **渲染管道从未真正启动**（平台再无任何上报）→ 10 秒的曲子走不完 → 干等 30s 定时器重试。
  ///
  /// 根因：**本项目从未调用过 `AudioSession.instance.configure(...)`**（全仓库 grep 为空）。
  /// Android 上音频会话未声明时首次 `play()` 会卡在 ready 不渲染；一旦有 SFX 播过（SFX 播放器
  /// 用 just_audio 默认 `handleInterruptions: true`，其内部会自行配置/激活会话），后续氛围音
  /// 即恢复正常——这正是「首次不响、之后就响」的成因。
  ///
  /// 修法：在**任何播放器首次使用前**声明一次会话（Android 需 `AudioSessionConfiguration.music()`；
  /// iOS 用 `AVAudioSessionCategory.playback` 以便与静音键共存——本 App 的 BGM 应在静音模式下
  /// 仍可听见，这正是 just_audio 官方 `music()` 配置的语义）。
  ///
  /// 幂等：由 [_sessionConfigured]（成功态）+ [_sessionConfigFuture]（在途共享）共同守卫——
  /// **成功只配置一次**（并发调用共享同一在途 Future，见 [_configureAudioSession]）；
  /// **失败保持未配置态 → 下次调用自动重试**；任何失败静默（缺插件的 headless 测试环境
  /// `AudioSession.instance` 已由 audio_session 内部 try/catch 处理）。
  ///
  /// ⚠️ 已完成路径必须**现场生成新 Future**（`Future.value()`），**不能**把旧的已完成
  /// Future 直接返回给调用方 `await`——跨 Zone 会导致回调永不执行（见 [_sessionConfigFuture]）。
  Future<void> _ensureAudioSessionConfigured() => _sessionConfigured
      ? Future<void>.value()
      : (_sessionConfigFuture ??= _configureAudioSession());

  Future<void> _configureAudioSession() async {
    try {
      final AudioSession session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      _sessionConfigured = true; // 成功才置位（幂等：并发/后续调用都不会重复配置）
    } catch (_) {
      // 🔴 F116-C：失败**不置位**。原实现把 `_audioSessionConfigured = true` 写在 try
      // **之前**（「先置位：并发调用只真正配置一次，且失败不反复重试」），代价是**一次冷启动
      // 失败 = 本进程此后所有播放都可能「哑起播」且永不重试**——而「会话未声明 → 冷启动首次
      // `play()` 卡 ready 不渲染」正是 F86 的真机根因。改为：失败即保持未配置态（下次调用
      // 重新尝试），成功才置位（仍只配置一次）。
    } finally {
      // 在途标记用完即清：后续路径一律由 [_sessionConfigured] 决定（成功短路 / 失败重试）。
      _sessionConfigFuture = null;
    }
  }

  /// 播放一次花园氛围音（`assets/audio/bgm/background.mp3`，约 10s，不循环）。
  ///
  /// 玄参 2026-09-28 拍板口径：**花园 tab 内每 30s 播一次**（进入立即播一次），
  /// 离开花园 tab 由花园页调 [stopGardenAmbient] 停止；受 [_bgmOn]（设置「背景音乐」）
  /// 控制，关闭时静默跳过。与专注页 BGM（[startBgm]，循环）**独立播放器**，互不打断。
  /// 资源缺失静默跳过（fire-and-forget，不阻塞 UI）。
  ///
  /// 后台挂起（[_suspendedForBackground]）期间一律跳过（F70 闸门）：否则花园页 30s
  /// 定时器会在退后台/锁屏后把氛围音重新拉起（玄参 2026-10-05 实测 bug）。
  void playGardenAmbient() {
    // F138：测试可见的「起播请求」计数（入口处同步递增，与开关 / 成败无关）。
    _gardenAmbientPlayCalls++;
    // fire-and-forget：生产路径不阻塞 UI（起播流程自身已在几百毫秒内返回，见 D1 修复）。
    unawaited(playGardenAmbientAndWait());
  }

  /// 触发一次花园氛围音起播并**等待起播流程结束**（[playGardenAmbient] 的可 await 版）。
  ///
  /// 生产路径 [playGardenAmbient] 只是本方法的 `unawaited` 包装；D1 回归护栏测试直接
  /// `await` 本方法，断言「起播流程在几百毫秒内返回、**绝不等于整首歌时长**」。
  @visibleForTesting
  Future<void> playGardenAmbientAndWait() async {
    // F70：挂起态（退后台 / 锁屏）一律不记意图、不发声。
    if (_suspendedForBackground) {
      return;
    }
    // D 修复（玄参 2026-10-07 复测「首次进花园仍不响」）：「花园要播」这一**意图/事实**
    // 必须**先于**开关判定记录——否则冷启动时 [_bgmOn] 仍是默认 false，本调用直接 return、
    // 不留任何痕迹，之后设置变 true 也无人补播（只能等 30s 定时器 / 切 tab）。
    // 记意图后若开关未允许则直接返回（不发声）；设置迟到由 [applySettings] 补播。
    _ambientShouldPlay = true;
    if (!_bgmOn) {
      return;
    }
    if (_ambientPlaying) {
      return;
    }
    await _playGardenAmbient();
  }

  /// 有限次重试地启动氛围音（F82，玄参 2026-10-07）——纯函数，便于 headless 单测。
  ///
  /// 冷启动首次使用播放器前 `clearAssetCache()` 清了 just_audio 的资产拷贝缓存，
  /// 随后首次 `setAsset` / `play()` 可能失败或**返回后实际未在播**（[_isPlaying] 为 false）。
  /// 故：每次尝试走 [start]（stop→setAsset→seek→play），成功判据 = 无异常 **且**
  /// [_isPlaying] 为真；失败则隔 [retryDelay] 再试，最多 [maxAttempts] 次。
  ///
  /// [shouldAbort] 命中（退后台 / 氛围音代际失效）→ 立刻调 [onAbort]（停播）并返回 false，
  /// **不发声**（F70 v2 / F71 v3 约束不变）。
  /// 返回 true = 已成功启动（调用方据此置「应播」标记）；false = 有限次仍失败（静默放弃）。
  ///
  /// [onError]（可选，真机诊断）：某次 [start] 抛错时回调（带 0 基 attempt 与异常对象），
  /// 便于把「为什么没起来」打到日志；不传则行为与既有一致（向后兼容，不破既有单测）。
  static Future<bool> startAmbientWithRetries({
    required Future<void> Function() start,
    required bool Function() isPlaying,
    required bool Function() shouldAbort,
    required Future<void> Function() onAbort,
    int maxAttempts = kAmbientStartAttempts,
    Duration retryDelay = const Duration(milliseconds: kAmbientRetryDelayMs),
    void Function(int attempt, Object error)? onError,
  }) async {
    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      if (shouldAbort()) {
        await onAbort();
        return false;
      }
      if (attempt > 0) {
        await Future<void>.delayed(retryDelay);
        if (shouldAbort()) {
          await onAbort();
          return false;
        }
      }
      try {
        await start();
      } catch (e) {
        onError?.call(attempt, e);
        continue; // 加载 / 播放启动失败 → 重试
      }
      if (shouldAbort()) {
        await onAbort();
        return false;
      }
      if (isPlaying()) return true; // 确已启动
      // play() 返回但未真正在播 → 重试
    }
    await onAbort(); // 有限次仍失败：确保不留残响，静默放弃
    return false;
  }

  /// 有限轮询判定「`play()` 是否真的起播」（D1 修复，玄参 2026-10-07 真机日志锁定）。
  ///
  /// **两处共用**：① 花园氛围音 [_playGardenAmbientGuarded]（D1）；② 一次性音效
  /// [_playSfxPaths]（**F116-C**：由「`await play()` 返回即认为成功」改成「起播确认」——
  /// 原来遇到静默哑起播就彻底无声，既不重试、也无任何日志）。
  ///
  /// 背景：just_audio 0.9.46 的 `AudioPlayer.play()` 返回的 Future **只在 pause / stop /
  /// 播放完成时才完成**（`just_audio.dart:975` `await playCompleter.future`）——`await play()`
  /// 会**阻塞整首歌**（真机日志实测：单曲 10.3s，冷启动甚至 67s）。故一律改为
  /// `unawaited(play())` 发起播放，再用本方法**有限轮询**判定是否真的起播。
  ///
  /// 🔴 **`playing` 是乐观置位、不能当「已发声」的判据**（D1-v2，真机日志实锤）：
  /// just_audio 的 `play()` 在首个 await **之前**就 `_playingSubject.add(true)`
  /// （`just_audio.dart:948`），冷启动时 ExoPlayer 可能卡在 `ready` 而**渲染从未开始**
  /// —— `playing=true` 却永远没有 `completed`。真机日志铁证（`/tmp/amb_r5.log` 末次冷启动）：
  /// ✗ 卡死轮 `22:52:36.620 playing=true ready` → 之后 **29.5 秒零事件、无 completed**；
  ///   ✓ 正常轮 `22:53:06.219` → `22:53:16.536 completed`（实播 10.32s）。
  /// 症状 = 玄参真机反馈「首进花园不响，约 30s 后才响」。
  /// 故本方法判据取 `playing && processingState != idle`（**不单独信 `playing`**）。
  ///
  /// ⚠️ **本方法无法区分「哑起播」与「正常起播」，只能如实汇报；氛围音的真正修复在
  /// [_ensureAudioSessionConfigured]**（Android 音频会话未声明 → 冷启动首次 `play()` 卡在
  /// `ready` 不渲染；一旦有 SFX 播过，会话被激活，后续氛围音即正常）。
  ///
  /// ⚠️ **也不能用 `player.position`**：`:590 _getPositionFor` 在 `playing && ready` 时返回
  /// `updatePosition + (now - updateTime)`——即使平台零上报也会随时间凭空增长，卡死时
  /// `position` 照样 > 0 → 判据形同虚设（本轮实测确认）。
  ///
  /// 轮询窗口 20ms × 最多 10 次 ≈ 200ms（真机实测起播 40~250ms 内完成），**绝不等于整首歌**。
  /// ✅ 正常起播时**首次检查即命中、零延迟返回**（不产生任何 `Future.delayed`）。
  static Future<bool> _pollPlaybackStarted(
    AudioPlayer player, {
    Duration pollInterval = const Duration(milliseconds: 20),
    int pollMaxCount = 10,
  }) async {
    for (int i = 0; i < pollMaxCount; i++) {
      if (player.playing && player.processingState != ProcessingState.idle) {
        return true;
      }
      await Future<void>.delayed(pollInterval);
    }
    return player.playing;
  }

  /// **有界**加载资源（F133）：把「可能永不返回」的 `setAsset` 变成「有界失败」。
  ///
  /// 🔴 根因见 [_playGardenAmbientGuarded] 内注释：just_audio 的 `setAsset` Future 只在
  /// 拿到 `ready` 时完成；加载途中被 `stop()` 打断会被平台**丢弃**——既不完成也不抛错。
  /// 不加超时 → 整个起播协程永久挂起 → `finally` 不执行 → 重入闸门永久关死
  /// （iPad 13 实测：此后每 30s 一条 `skip: _ambientStarting`，只能杀 App 恢复）。
  ///
  /// 返回 `true` = 加载完成（或加载失败但**已抛错**，由 [startAmbientWithRetries] 的
  /// `try/catch` 兜）；`false` = **超时**，调用方必须丢弃该播放器（它仍卡在 `loading`，
  /// 会继续占着共享音频会话）。
  ///
  /// 独立成静态纯函数便于 headless 单测（真机才有的「平台永不返回」用永不完成的
  /// Future 即可复现）。
  @visibleForTesting
  static Future<bool> loadAssetBounded(
    Future<void> Function() load, {
    int timeoutMs = kAmbientSetAssetTimeoutMs,
  }) async {
    try {
      await load().timeout(Duration(milliseconds: timeoutMs));
      return true;
    } on TimeoutException {
      return false;
    }
  }

  /// 丢弃一个**卡死**的氛围音播放器（F133）：解引用 + 取消状态订阅 + 异步释放。
  ///
  /// ⚠️ 仅在 `identical(_ambientPlayer, player)` 时生效——僵尸体复位后可能已由新流程
  /// 建了新播放器，绝不能误杀。
  /// ⚠️ 释放一律 fire-and-forget：卡住的平台调用可能连 `dispose()` 一起挂住，`await`
  /// 会让本轮起播重新陷入「永不返回」。
  void _discardAmbientPlayer(AudioPlayer player) {
    if (!identical(_ambientPlayer, player)) return;
    _ambientPlayer = null;
    unawaited(_ambientStateSub?.cancel() ?? Future<void>.value());
    _ambientStateSub = null; // 置空 → 新播放器会重新挂自愈监听
    unawaited(_disposeQuietly(player));
  }

  Future<void> _playGardenAmbient() async {
    // F70 v2：直呼路径（自愈监听）兜底闸门——挂起态一律不进入加载流程。
    if (_suspendedForBackground) {
      return;
    }
    // D1-v3 重入闸门：同一时刻只允许**一个**起播流程在跑。必须同步置位——下面第一个
    // await（取播放器）会让出事件循环，并发调用方会在这段时间里同时进入。
    //
    // F133 僵尸门兜底（玄参 2026-10-19 iPad 13 真机）：平台侧卡死会让 `finally` 永不执行
    // → 闸门永久 `true`。此处按「置位时刻」判僵尸：持有超过 [kAmbientStartGateStuckMs]
    // 即强制复位（正常起播最慢也就 ~1s，20s 绝不误伤）——把「只能杀 App」降级为「等一轮」。
    if (_ambientStarting) {
      final DateTime? since = _ambientStartingSince;
      final Duration held =
          since == null ? Duration.zero : DateTime.now().difference(since);
      if (since != null &&
          held > const Duration(milliseconds: kAmbientStartGateStuckMs)) {
        _ambientStarting = false;
        _ambientStartingSince = null;
        // 递增代际 → 那个僵死的在途流程（若它真的醒来了）在每个 await 间隙都会被判作废，
        // 绝不允许它和新流程同时操作同一个播放器。⚠️ 刻意**不**动 `_ambientShouldPlay`：
        // 用户意图仍是「要播」，只是这一轮卡住了。
        _ambientGeneration++;
      } else {
        return;
      }
    }
    _ambientStarting = true;
    _ambientStartingSince = DateTime.now();
    try {
      await _playGardenAmbientGuarded();
    } finally {
      _ambientStarting = false;
      _ambientStartingSince = null;
    }
  }

  /// 仅供测试：把起播闸门伪造成「已被持有 [ago]」的僵尸态（覆盖 F133 兜底路径）。
  ///
  /// 不能用 `tester.pump(duration)` 推进——`fake_async` 不代理 `DateTime.now()`，
  /// 故直接改写「置位时刻」而不是等真实时间流逝。
  @visibleForTesting
  void debugSetAmbientGateStuck({
    bool stuck = true,
    Duration ago = const Duration(seconds: 30),
  }) {
    _ambientStarting = stuck;
    _ambientStartingSince = stuck ? DateTime.now().subtract(ago) : null;
  }

  /// [_playGardenAmbient] 的真正实现（由重入闸门 [_ambientStarting] 串行化后调用）。
  Future<void> _playGardenAmbientGuarded() async {
    // F71 v3（玄参 2026-10-07 真机复测「切 tab 后音乐暂停一下又继续播完」）：
    // 代际 guard——每次 [stopGardenAmbient] 递增代际，本函数在每个 await 间隙后
    // 校验代际，被 stop 过的在途加载/启动一律作废。
    final int gen = _ambientGeneration;
    final AudioPlayer? player = await _ambient;
    if (player == null) {
      return; // 播放器构造失败：静默降级
    }
    if (!_bgmOn) {
      return;
    }
    if (gen != _ambientGeneration) {
      return; // 等待播放器构造期间已被 stop：作废
    }
    _attachAmbientHeal(player); // 首次拿到播放器时挂自愈监听（幂等）
    _ambientPlaying = true;
    _ambientReloading = true; // 主动重载窗口：自愈监听忽略期间的暂停事件
    bool shouldAbort() => _suspendedForBackground || gen != _ambientGeneration;
    // D1 修复：本次 `start()` **有界轮询**的起播判定结果——[startAmbientWithRetries] 的
    // `isPlaying()` 即取此值（不再取 `await player.play()` 之后的 `player.playing`，因为
    // 我们**不再 await play()**，见 [start] 内注释）。
    bool polledStarted = false;
    try {
      final bool started = await startAmbientWithRetries(
        start: () async {
          // F133：每次尝试都**重新取**播放器——上一次尝试可能因 `setAsset` 超时被丢弃
          // （见下方 `on TimeoutException`），重建后必须换成新实例，否则会对已释放的
          // 播放器继续操作。
          final AudioPlayer? p = await _ambient;
          if (p == null) {
            polledStarted = false;
            return;
          }
          _attachAmbientHeal(p); // 幂等；重建后会重新挂到新播放器上
          await p.stop();
          // 🔴 F133（玄参 2026-10-19 iPad 13 真机日志锁定）：`setAsset` 返回的 Future
          // **只在拿到 `ready` 时完成**；加载途中被 `stop()`（= 孩子退出花园 / 切 tab）
          // 打断后，平台侧的等待被**丢弃**——既不完成也不抛错，`await` 永远不返回。
          // 后果链：本函数卡在 `try` 内 → `finally` 不执行 → [_ambientStarting] 永久 true
          // （且 `stopGardenAmbient` 只清 `_ambientPlaying`、不清闸门）→ 该进程内氛围音
          // 再也不起播，**只能杀 App**（真机日志：此后每 30s 一条 `skip: _ambientStarting`）。
          // 故加载一律**有界**：超时即当本次失败。
          final bool loaded = await loadAssetBounded(
            () => p.setAsset(kGardenAmbientAsset),
          );
          if (!loaded) {
            // 丢弃：卡在 `loading` 的播放器会一直占着共享音频会话，连 SFX 都可能被堵
            // （iPad 13 实测「花园里所有操作都没声」）。下一轮 `await _ambient` 会重建。
            if (shouldAbort()) {
              polledStarted = false;
              return; // 已被 stop / 僵尸体复位作废 → 绝不误杀新流程的播放器
            }
            _discardAmbientPlayer(p);
            polledStarted = false;
            return;
          }
          await p.seek(Duration.zero);
          // A 项：每次重新起播都从**满音量**开始（清掉上一轮可能残留的 duck 压低）。
          await p.setVolume(1.0);
          _ambientDucked = false; // 起播即视作退出 duck 压低态
          // F70 v2：setAsset 是几百 ms 的异步间隙，期间可能退后台或离开花园 tab
          // → play() 前二次复查，命中则停播、绝不发声。
          if (shouldAbort()) {
            await p.stop();
            polledStarted = false;
            return;
          }
          // D1 修复（致命，玄参 2026-10-07 真机日志锁定）：**绝不 await `player.play()`**。
          // just_audio 0.9.46 的 `AudioPlayer.play()` 返回的 Future **只在 pause / stop /
          // 播放完成时才完成**（`just_audio.dart:975` `await playCompleter.future`）——`await`
          // 它会阻塞**整首歌**（真机日志实测：单曲 10.3s，冷启动甚至 67s）。期间
          // [_ambientPlaying] 加载窗口一直开着（直到 finally 才复位），使 30s 定时器 / 切 tab
          // 回花园的再次起播被 [playGardenAmbient] 的 `skip: _ambientPlaying` 静默吞掉 →
          // 「首进花园不响」。改为「发起播放（不 await）」+ **有限轮询**判定是否真的起播
          // （[_pollPlaybackStarted]，约 20ms × ≤10 ≈ 200ms 内返回）。
          unawaited(p.play());
          polledStarted = await _pollPlaybackStarted(p);
        },
        isPlaying: () {
          return polledStarted; // D1：用「有限轮询结果」判定，而非阻塞后的 readback
        },
        shouldAbort: shouldAbort,
        // F133：播放器可能已在上一轮被丢弃重建 → 取**当前**实例，缺失即无操作
        // （原实现闭包捕获首个 `player`，重建后会去 stop 一个已释放的实例）。
        onAbort: () async {
          final AudioPlayer? p = _ambientPlayer;
          if (p == null) return;
          try {
            await p.stop();
          } catch (_) {
            // 静默降级。
          }
        },
        onError: (int attempt, Object e) {
        },
      );
      // F82：仅「确已启动」才置应播标记；未成功则静默放弃（等自愈监听 / 下一轮定时器）。
      if (started) {
        _ambientShouldPlay = true;
        _ambientRetryCount = 0;
        _ambientRetryTimer?.cancel();
        _ambientRetryTimer = null;
      } else if (shouldAbort()) {
        // 起播失败但根因是「已退后台 / 已被 stop / 代际已变」→ 这不是「冷启动起不来」，
        // **绝不挂重试**（否则遗留一个 1.5s Timer：真机无意义、测试会判 pending timer）。
      } else {
        _scheduleAmbientFailureRetry(gen);
      }
    } finally {
      _ambientReloading = false;
      _ambientPlaying = false;
    }
  }

  /// 氛围音起播**有限次失败**后，挂一个**有界重试**（~1.5s 后重试、最多 N 次）。
  ///
  /// 玄参 2026-10-07 真机复测「首进花园仍不响」：冷启动时 iOS 音频会话尚未就绪，
  /// [startAmbientWithRetries]（3×400ms≈1.2s）可能**全败** → 原逻辑只能**干等 30s**
  /// 定时器 / 切 tab。此处叠加**有界**（不是无限）重试：带代际守卫，成功 / 放弃 / stop /
  /// dispose 一律取消；**不改动任何既有防护**（重试、自愈监听、30s 定时器都保留）。
  ///
  /// [gen] = 发起本次起播时的代际；挂前与每次触发时均校验，**代际已变即放弃**
  /// （已被 stop / dispose 作废 → 不遗留无意义定时器）。
  void _scheduleAmbientFailureRetry(int gen) {
    if (gen != _ambientGeneration) {
      return;
    }
    if (_ambientRetryCount >= _kAmbientFailureRetryAttempts) {
      return;
    }
    _ambientRetryTimer?.cancel();
    _ambientRetryTimer = Timer(
      const Duration(milliseconds: _kAmbientFailureRetryDelayMs),
      () {
        _ambientRetryTimer = null;
        if (gen != _ambientGeneration) {
          return;
        }
        if (_suspendedForBackground || !_bgmOn || !_ambientShouldPlay) {
          return;
        }
        if (_ambientRunning) {
          return;
        }
        _ambientRetryCount++;
        unawaited(_playGardenAmbient());
      },
    );
  }

  /// 停止花园氛围音（离开花园 tab 时由花园页调用；保留播放器便于复用）。
  ///
  /// ⚠️ 必须**先**把 [_ambientShouldPlay] 翻 false 再 stop——否则主动 stop 触发的
  /// 状态事件会被自愈监听误判为「被打断」而立刻续播（离开花园后音乐阴魂不散）。
  /// ⚠️ F71 v3：同时递增 [_ambientGeneration] 作废一切在途加载/启动（见
  /// [_playGardenAmbient] 的代际 guard）。
  /// ## [reason]（真机诊断）
  /// 各调用点传入便于日志区分：`'leave'`（离开花园 tab）/ `'bgmOff'`（设置关 BGM）/
  /// `'suspend'`（退后台 / 锁屏）/ `'dispose'`。
  Future<void> stopGardenAmbient({String reason = 'unspecified'}) async {
    _ambientRetryTimer?.cancel(); // 离开/停播即作废失败重试
    _ambientRetryTimer = null;
    _ambientRetryCount = 0;
    _ambientGeneration++;
    _ambientShouldPlay = false;
    _ambientPlaying = false;
    _ambientDucked = false;
    if (_ambientPlayer == null) return;
    try {
      await _ambientPlayer!.stop();
      await _ambientPlayer!.seek(Duration.zero);
    } catch (_) {
      // 静默降级。
    }
  }

  // ── 许愿树页专属背景音（C137，玄参 2026-11-22）────────────────────────────────

  /// 起播许愿树页专属背景音（**幂等**：已在循环中则直接返回）。
  ///
  /// 循环语义（C138 对齐花园：每 30s 起播一次）：
  ///
  /// ```text
  /// while (未停) {
  ///   setAsset → setVolume(kWishTreeAmbientVolume) → play() → 等「本遍播完」
  ///   → 静默 (kWishTreeAmbientGapSeconds − 本轮曲长占时) 秒 → 再播
  /// }
  /// ```
  ///
  /// 与花园 [kGardenAmbientIntervalSeconds] 同口径：起播间隔恒为 30s。实现上仍是
  /// 「播放完成事件 → 等待 → 再播」的顺序协程（非 `Timer.periodic`），四重防护保留。
  ///
  /// 三重防护（照花园既有口径，但落点是本音**自己的**代际 / 标记，不碰花园那一套）：
  /// 1. **幂等闸门** [_wishAmbientLooping]：重复调用（重复进入 / 设置同步多次）不叠第二条循环；
  /// 2. **代际** [_wishAmbientGeneration]：每个 `await` 间隙后校验，被 [stopWishTreeAmbient]
  ///    作废的在途流程一律让位退出，**绝不**在过期后继续 `setAsset` / `play`；
  /// 3. **意图** [_wishAmbientShouldPlay]：页面离开即 false，循环据此收尾。
  ///
  /// 异常一律 try/catch 静默（音频失败绝不能阻塞页面）；播放器构造失败（无音频后端）
  /// 直接放弃本轮循环，静默降级。
  Future<void> startWishTreeAmbient() async {
    // 测试可见的「起播请求」计数（入口处同步递增，与开关 / 幂等 / 成败无关）。
    _wishAmbientPlayCalls++;
    if (_wishAmbientLooping) {
      return; // 幂等：循环已在跑（可能正处于静默间隔）
    }
    // 意图**先于**开关判定记录（照 [playGardenAmbientAndWait] 的 F82-b 口径）：
    // 冷启动时 [_bgmOn] 还是默认 false，若此处不留痕迹，之后设置变 true 也无人补播。
    _wishAmbientShouldPlay = true;
    if (!_bgmOn) {
      return; // 开关未允许：不发声，等 [applySettings] 补播
    }
    if (_suspendedForBackground) {
      return; // 退后台 / 锁屏：不记循环，回前台由 [resumeFromBackground] 续播
    }
    _wishAmbientLooping = true;
    final int gen = ++_wishAmbientGeneration;
    try {
      // 上一次 stop 的平台侧收尾可能还在飞（`AudioPlayer.stop()` →
      // `_setPlatformActive(false)`，几百 ms 级）。等它落地再起播，避免 just_audio 内部
      // activation 序列被交叉打断：真实现里会抛
      // `PlatformException(abort, Loading interrupted)`（本轮无声，等下一轮自愈）。
      // 场景：用户在许愿树页把「背景音乐」关掉又立刻打开。
      final Future<void>? pendingStop = _wishAmbientPendingStop;
      _wishAmbientPendingStop = null;
      if (pendingStop != null) {
        try {
          await pendingStop;
        } catch (_) {
          // 上一次 stop 失败无意义：本就在停止路径上。
        }
      }
      await _runWishTreeAmbientLoop(gen);
    } catch (_) {
      // 兜底静默：本方法由页面 `unawaited(...)` 调用，任何外抛都会变成未捕获的
      // 异步异常（页面侧不该因音频失败而受影响），故这里一律吞掉。
    } finally {
      // ⚠️ 只在「代际仍属于本循环」时复位：停播后立刻重进页面会起新循环（新代际），
      // 旧循环的 finally 绝不能把新循环的闸门关掉。
      if (gen == _wishAmbientGeneration) {
        _wishAmbientLooping = false;
      }
    }
  }

  /// 许愿树音的主循环体（由 [startWishTreeAmbient] 串行化后调用）。
  ///
  /// [gen] = 本次循环的代际号；任何 `await` 之后都必须用 [_wishAmbientHalted] 校验，
  /// 过期立即 `break`（连静默间隔都不进）。
  Future<void> _runWishTreeAmbientLoop(int gen) async {
    // 连续失败计数：本轮失败时改走**短间隔**重试（照花园 F82 首播重试口径），
    // 达上限即静默放弃（等下次进页面重来），不无限重试、也不留残响。
    int failures = 0;
    while (true) {
      if (_wishAmbientHalted(gen)) break;
      // C138：记本轮**起播时刻**。对齐花园「每 30s 触发一次」——等待须扣除本轮曲长
      // 占时（真机 10.08s），使两次 play() 起点间隔恒 30s，而非原「播完再等 30s」的
      // 40s 周期。测试里 emitCompleted 近乎即时 ⇒ played≈0，原时序断言仍成立。
      final DateTime roundStartedAt = DateTime.now();
      final AudioPlayer? player = await _wishAmbient;
      if (player == null) break; // 播放器构造失败：静默放弃（无音频后端）
      if (_wishAmbientHalted(gen)) break;
      bool roundOk = false;
      try {
        // 🔴 每轮先 `stop()`（与花园 `start()` 里 `await p.stop()` 同一理由，必做）：
        // just_audio 在「播完（completed）」后 **`playing` 仍是 true**，不 stop 就直接
        // `play()` 会被 `play()` 开头的 `if (playing) return;` 静默挡掉 —— 表现为
        // 「播一遍之后再也不响」。`stop()` 同时把平台播放器复位（playCompleter / 位置 /
        // 状态流），下一遍才是干净的从头播。
        await player.stop();
        if (_wishAmbientHalted(gen)) break;
        // F133 同源：`setAsset` 的 Future **只在拿到 ready 时完成**，加载途中被 `stop()`
        // 打断会被平台丢弃（既不完成也不抛错）。若不加界，本循环会永久挂住
        // ⇒ [_wishAmbientLooping] 卡 true ⇒ 本进程内再也起不来（只能杀 App）。
        // 复用手边既有的有界加载器，超时即当本轮失败。
        final bool loaded = await loadAssetBounded(
          () => player.setAsset(kWishTreeAmbientAsset),
        );
        if (_wishAmbientHalted(gen)) break;
        if (!loaded) {
          // 卡在 `loading` 的播放器会继续占着共享音频会话（连 SFX 都可能被堵）：
          // 丢弃它，下一轮 `await _wishAmbient` 会重建（宁可重建也不留僵尸体）。
          _discardWishAmbientPlayer(player);
        } else {
          await player.seek(Duration.zero);
          // C138：许愿树音音量减半（1.0 → 0.5）；只改本播放器，花园 / SFX 音量不动。
          await player.setVolume(kWishTreeAmbientVolume);
          if (_wishAmbientHalted(gen)) break;
          // ⚠️ just_audio 0.9.46 的 `play()` **不等待播完**（`_sendPlayRequest` 里平台
          // play 请求一返回就 `complete()`，见 `just_audio.dart:998-1005`），因此
          // 「播完」必须另行等待 [ProcessingState.completed]（见下）。
          await player.play();
          await _awaitWishAmbientCompleted(player);
          // ⚠️ 必须马上再校验一次：被 stop 时 [_cancelWishAmbientWait] 会**提前完成**
          // 上面这个等待器，流程会从这里醒来；此时绝不能继续走「静默间隔」分支
          // （否则会挂出一个无人认领的 Timer）。
          if (_wishAmbientHalted(gen)) break;
          roundOk = true;
        }
      } catch (_) {
        // 静默降级：加载 / 播放失败（含「加载被 stop 打断」的 PlatformException）退到下一轮。
      }
      if (_wishAmbientHalted(gen)) break;
      if (roundOk) {
        failures = 0;
        // C138：对齐花园「每 30s 播一次」——等待 = 周期 − 本轮播放占时。
        // 真机曲 10.08s ⇒ 静默约 20s，两次起播间隔恒 30s（原本静默满 30s = 40s 周期）。
        final Duration played = DateTime.now().difference(roundStartedAt);
        final Duration remaining = _wishAmbientGap > played
            ? _wishAmbientGap - played
            : _kWishAmbientRetryGap; // 曲长异常超过周期：留一个短间隔，避免空转
        await _waitWishAmbientGap(remaining);
      } else {
        failures++;
        if (failures >= _kWishAmbientMaxConsecutiveFailures) {
          break; // 连续失败：静默放弃本轮循环（下次进页面重建，不无限刷）
        }
        await _waitWishAmbientGap(_kWishAmbientRetryGap);
      }
      if (_wishAmbientHalted(gen)) break;
    }
  }

  /// 「本遍已播完」的等待器：听 `processingStateStream` 等
  /// [ProcessingState.completed]（被 stop / dispose 打断时由
  /// [_cancelWishAmbientWait] 提前完成）。
  ///
  /// ⚠️ **有界**（本曲时长 + 5s 余量）：真机存在「哑起播」风险（F86：`playing == true`
  /// 却从不渲染、也永远不发 `completed`），无界等待会让循环永久挂住、页面重进也无法重播。
  /// 超时即视作本轮结束 → 进入静默间隔 → 下一轮自愈。
  Future<void> _awaitWishAmbientCompleted(AudioPlayer player) {
    final Completer<void> done = Completer<void>();
    _wishAmbientPlayDone = done;
    final StreamSubscription<ProcessingState> sub =
        player.processingStateStream.listen(
      (ProcessingState state) {
        if (state == ProcessingState.completed && !done.isCompleted) {
          done.complete();
        }
      },
      onError: (Object _) {
        if (!done.isCompleted) done.complete(); // 平台事件流出错：当作本轮结束
      },
    );
    _wishAmbientDoneSub = sub;
    final Duration bound = (player.duration ?? _kWishAmbientDefaultTrackLength) +
        _kWishAmbientCompletionSlack;
    return done.future
        .timeout(bound, onTimeout: () {
          // 见上：哑起播 / 平台未上报 completed → 有界放弃本轮。
        })
        .whenComplete(() {
          unawaited(sub.cancel());
          if (identical(_wishAmbientDoneSub, sub)) _wishAmbientDoneSub = null;
          if (identical(_wishAmbientPlayDone, done)) _wishAmbientPlayDone = null;
        });
  }

  /// 静默 [gap]（C138：生产值 = 周期 30s − 本轮曲长占时，可被
  /// [stopWishTreeAmbient] 立即打断；失败重试时传 [_kWishAmbientRetryGap]）。
  Future<void> _waitWishAmbientGap(Duration gap) {
    final Completer<void> done = Completer<void>();
    _wishAmbientGapCompleter = done;
    _wishAmbientGapTimer = Timer(gap, () {
      _wishAmbientGapTimer = null;
      if (!done.isCompleted) done.complete();
    });
    return done.future;
  }

  /// 中断并清空「静默间隔」与「等待播完」两个等待器（stop / dispose 用）。
  ///
  /// 两者都用 [Completer] 承载：完成它 → 对应 `await` 醒来看 [_wishAmbientHalted] → 退出，
  /// 且**不遗留任何 Timer**（否则 widget 测试会因 pending timer 判失败）。
  void _cancelWishAmbientWait() {
    _wishAmbientGapTimer?.cancel();
    _wishAmbientGapTimer = null;
    final Completer<void>? gap = _wishAmbientGapCompleter;
    _wishAmbientGapCompleter = null;
    if (gap != null && !gap.isCompleted) gap.complete();

    unawaited(_wishAmbientDoneSub?.cancel() ?? Future<void>.value());
    _wishAmbientDoneSub = null;
    final Completer<void>? played = _wishAmbientPlayDone;
    _wishAmbientPlayDone = null;
    if (played != null && !played.isCompleted) played.complete();
  }

  /// 本循环是否该收尾退出（代际过期 / 已停 / 意图撤销 / 退后台）。
  bool _wishAmbientHalted(int gen) =>
      !_wishAmbientLooping ||
      gen != _wishAmbientGeneration ||
      !_wishAmbientShouldPlay ||
      _suspendedForBackground;

  /// 丢弃一个**卡死**的许愿树音播放器（F133 同源；不复用花园的
  /// [_discardAmbientPlayer]，那条是花园播放器专用、还带自愈订阅清理）。
  void _discardWishAmbientPlayer(AudioPlayer player) {
    if (!identical(_wishAmbientPlayer, player)) return; // 绝不误杀已重建的新实例
    _wishAmbientPlayer = null;
    unawaited(_disposeQuietly(player)); // fire-and-forget：卡住的 dispose 不能 await
  }

  /// 停止许愿树音（离开许愿树页 / 设置关 BGM / 退后台 / dispose 时调用）。
  ///
  /// 顺序**固定**：先递增代际（作废在途加载与等待）→ 翻 _wishAmbientLooping / 意图 →
  /// 中断等待器 → 最后才 `stop()` 播放器。反过来会让在途流程醒来后「看起来仍应播」
  /// 而继续 `setAsset` / `play`（花园 F71 v3 的同源教训）。
  ///
  /// ## [reason]（真机诊断）
  /// 各调用点传入便于日志区分：`'leave'`（离开许愿树页）/ `'bgmOff'`（设置关 BGM）/
  /// `'suspend'`（退后台 / 锁屏）/ `'dispose'` / `'test'`。
  ///
  /// ## [keepIntent]
  /// `true` = 只停播、**保留**「页内应播」意图（[_wishAmbientShouldPlay] 不动）。
  /// 用于「设置里临时关掉背景音乐」：用户还在许愿树页，重新打开时必须补播，
  /// 而本页不会再次 `initState`，只能靠意图 + [applySettings] 补播。
  void stopWishTreeAmbient({String reason = '', bool keepIntent = false}) {
    _wishAmbientGeneration++;
    _wishAmbientLooping = false;
    if (!keepIntent) {
      _wishAmbientShouldPlay = false;
    }
    _cancelWishAmbientWait();
    final AudioPlayer? player = _wishAmbientPlayer;
    if (player == null) return;
    // fire-and-forget：stop() 内部会 `_setPlatformActive(false)`（几百 ms 级平台调用），
    // 页面 dispose 路径绝不能 await 它（会拖住卸载）。但把 Future 记下来，供紧接着的
    // [startWishTreeAmbient] 起播前等待（见 [_wishAmbientPendingStop]）。
    _wishAmbientPendingStop = _stopWishAmbientPlayerQuietly(player, reason);
    unawaited(_wishAmbientPendingStop);
  }

  /// 静默 `stop()`（失败无意义：停止路径本身已是终态，不刷日志）。
  static Future<void> _stopWishAmbientPlayerQuietly(
    AudioPlayer player,
    String reason,
  ) async {
    try {
      await player.stop();
    } catch (_) {
      // 静默降级（[reason] 仅为真机诊断留痕用）。
    }
  }

  /// 释放所有播放器（专注页 [dispose] 时调用；下次使用懒加载重建）。
  Future<void> dispose() async {
    _ambientRetryTimer?.cancel();
    _ambientRetryTimer = null;
    _ambientRetryCount = 0;
    await _ambientStateSub?.cancel();
    _ambientStateSub = null;
    _duckRestoreTimer?.cancel();
    _duckRestoreTimer = null;
    await _sfxDuckSub?.cancel();
    _sfxDuckSub = null;
    try {
      await _sfxPlayer?.dispose();
      await _bgmPlayer?.dispose();
      await _ambientPlayer?.dispose();
      await _wishAmbientPlayer?.dispose();
      await _battlePlayer?.dispose();
      for (final AudioPlayer? p in _sfxPool) {
        await p?.dispose();
      }
    } catch (_) {
      // 静默降级。
    }
    _sfxPlayer = null;
    _bgmPlayer = null;
    _ambientPlayer = null;
    _wishAmbientPlayer = null;
    _battlePlayer = null;
    _sfxPool.clear();
    _sfxPoolCursor = 0;
    // F203 连点修复：占位 / 已加载路径与槽位同生命周期，dispose 一并复位（字段维护约定）。
    _sfxPoolReserved
      ..clear()
      ..addAll(List<bool>.filled(kSfxOverlapPoolSize, false));
    _sfxPoolLoadedPath
      ..clear()
      ..addAll(List<String?>.filled(kSfxOverlapPoolSize, null));
    // C137：许愿树音一并作废（代际递增 ⇒ 在途循环醒来即退出；等待器全部中断）。
    _wishAmbientGeneration++;
    _wishAmbientLooping = false;
    _wishAmbientShouldPlay = false;
    _wishAmbientShouldPlayBeforeBackground = false;
    _wishAmbientPendingStop = null;
    _cancelWishAmbientWait();
    _ambientGeneration++; // F71 v3：作废一切在途氛围音加载/启动
    _bgmPlaying = false;
    _ambientPlaying = false;
    _ambientDucked = false;
    _ambientShouldPlay = false;
    _ambientReloading = false;
    _ambientStarting = false; // D1-v3：闸门复位，避免残留态卡死后续起播
    _ambientStartingSince = null; // F133：闸门置位时刻同步清空（字段维护约定）
    _suspendedForBackground = false;
    _bgmWasPlayingBeforeBackground = false;
    _ambientShouldPlayBeforeBackground = false;
  }

  /// 仅供测试：把单例恢复到「接近全新构造」的状态。
  ///
  /// ⚠️ **每个 `testWidgets` 之间必须调用一次**（放在这些测试文件的 `setUp` 里）。
  ///
  /// 为什么必须：[instance] 是**跨用例复用**的全局单例，而 `flutter_test` 给每个
  /// `testWidgets` 一套**独立的 FakeAsync Zone**。上一个用例创建的 [AudioPlayer] 及其平台侧
  /// 事件流属于**已销毁的 Zone** → 本用例 `setAsset` 内部**永远等不到 `ready` 事件**
  /// （`play` 从未发生），而 `load:` 已**同步**记录 → 断言仍然通过 = **假绿**（F116 收尾实测
  /// 发现，属**改动前既存**）。⚠️ 只能用本钩子：`garden_page.dart` 的音效是**直接调
  /// [instance]**（绕过 `audioServiceProvider`），`overrideWithValue` 无效。
  ///
  /// ⚠️ 本方法**同步**、**绝不 `await`** 任何来自旧 Zone 的 Future —— [dispose] 会 `await`
  /// 播放器的 `dispose()`，跨 Zone 时可能**永不返回**（与 §5.20 记录的「已完成 Future 跨
  /// Zone」同源）。释放动作一律 fire-and-forget。
  ///
  /// ⚠️ 维护约定：**将来新增「跨用例会残留」的状态字段，必须同步补到这里**（字段清单与
  /// [dispose] 对齐，避免漂移）。
  @visibleForTesting
  void resetForTest() {
    // 1) 释放并解引用三个播放器（**不 await**）。
    for (final AudioPlayer? p in <AudioPlayer?>[
      _sfxPlayer,
      _bgmPlayer,
      _ambientPlayer,
      _wishAmbientPlayer, // C137：许愿树音独立播放器一并释放
      _battlePlayer,
      ..._sfxPool, // F203：叠加池槽位一并释放
    ]) {
      unawaited(_disposeQuietly(p));
    }
    _sfxPlayer = null;
    _bgmPlayer = null;
    _ambientPlayer = null;
    _wishAmbientPlayer = null;
    _battlePlayer = null;
    _sfxPool.clear();
    _sfxPoolCursor = 0;
    // F203 连点修复：跨用例残留态一并复位（字段维护约定，与 dispose 对齐）。
    _sfxPoolReserved
      ..clear()
      ..addAll(List<bool>.filled(kSfxOverlapPoolSize, false));
    _sfxPoolLoadedPath
      ..clear()
      ..addAll(List<String?>.filled(kSfxOverlapPoolSize, null));
    _battlePlaying = false;
    _battleWasPlayingBeforeBackground = false;
    // 2) 与播放器绑定的定时器 / 订阅一并作废（否则它们仍引用旧播放器）。
    _ambientRetryTimer?.cancel();
    _ambientRetryTimer = null;
    _ambientRetryCount = 0;
    _duckRestoreTimer?.cancel();
    _duckRestoreTimer = null;
    unawaited(_ambientStateSub?.cancel() ?? Future<void>.value());
    _ambientStateSub = null;
    unawaited(_sfxDuckSub?.cancel() ?? Future<void>.value());
    _sfxDuckSub = null;
    // 3) 播放器 / 会话 / 缓存相关的幂等位与代际全部归零。
    _sfxGeneration = 0;
    _bgmPlaying = false;
    _ambientPlaying = false;
    _ambientDucked = false;
    _ambientShouldPlay = false;
    _ambientReloading = false;
    _ambientStarting = false;
    _ambientStartingSince = null; // F133：闸门置位时刻（与 dispose 字段清单对齐）
    _ambientGeneration++;
    _gardenAmbientPlayCalls = 0; // F138：起播请求计数（跨用例必须复位）
    // C137：许愿树音的全部跨用例残留态（字段清单与 [dispose] 对齐，避免漂移）。
    _cancelWishAmbientWait();
    _wishAmbientGeneration++;
    _wishAmbientLooping = false;
    _wishAmbientShouldPlay = false;
    _wishAmbientShouldPlayBeforeBackground = false;
    _wishAmbientPlayCalls = 0;
    _wishAmbientPendingStop = null;
    _wishAmbientGap = const Duration(seconds: kWishTreeAmbientGapSeconds);
    _sessionConfigured = false;
    _sessionConfigFuture = null;
    _assetCacheCleared = false;
    _assetCacheClearFuture = null;
    // 4) 刻意**不**动：`_soundOn` / `_bgmOn`（各用例自己用 `applySettings` 驱动）、
    //    `_suspendedForBackground` 等生命周期态（测试不涉及后台切换）。
  }

  /// 静默释放单个播放器（[resetForTest] 专用；失败无意义、不刷日志）。
  static Future<void> _disposeQuietly(AudioPlayer? player) async {
    if (player == null) return;
    try {
      await player.dispose();
    } catch (_) {
      // 静默降级。
    }
  }

  // ── 后台/锁屏暂停与恢复（F70，玄参 2026-10-05 反馈）─────────────────────

  /// **退后台 / 锁屏**：暂停一切音频（幂等）。
  ///
  /// 由外壳页生命周期监听（`child_shell_page.didChangeAppLifecycleState`）在
  /// `hidden` / `paused` 时调用。记录暂停前各通道的「应然」状态，回前台由
  /// [resumeFromBackground] 恢复。幂等：重复调用只生效第一次（hidden → paused
  /// 会连发两次）。
  Future<void> pauseAllForBackground() async {
    if (_suspendedForBackground) return;
    _suspendedForBackground = true;
    _bgmWasPlayingBeforeBackground = _bgmPlaying;
    _battleWasPlayingBeforeBackground = _battlePlaying;
    _ambientShouldPlayBeforeBackground = _ambientShouldPlay;
    // C137：许愿树音同样要随退后台停掉（否则锁屏后还在响 —— 正是 F70 的 bug 本体）。
    // 记录「暂停前是否应播」，回前台由 [resumeFromBackground] 续播。
    _wishAmbientShouldPlayBeforeBackground = _wishAmbientShouldPlay;
    await stopBgm();
    await stopGuardBattleBgm();
    await stopGardenAmbient(reason: 'suspend');
    stopWishTreeAmbient(reason: 'suspend');
  }

  /// **回前台**：恢复暂停前在播的通道（幂等；无在播通道则什么都不做）。
  ///
  /// 恢复即「从头播」：BGM 循环曲与氛围音都是短曲（10s 级），从头播无感知差异。
  Future<void> resumeFromBackground() async {
    if (!_suspendedForBackground) return;
    _suspendedForBackground = false;
    if (_bgmWasPlayingBeforeBackground) {
      _bgmWasPlayingBeforeBackground = false;
      unawaited(startBgm());
    }
    if (_battleWasPlayingBeforeBackground) {
      // 战斗若已结束，`stopGuardBattleBgm` 已清标记；标记还在 = 战场仍持着
      // （战场 dispose 也会停），安全续播。
      _battleWasPlayingBeforeBackground = false;
      unawaited(startGuardBattleBgm());
    }
    if (_ambientShouldPlayBeforeBackground) {
      _ambientShouldPlayBeforeBackground = false;
      unawaited(_playGardenAmbient());
    }
    // C137：许愿树音若在退后台前应播（用户仍停在许愿树页）→ 回前台续播一轮。
    if (_wishAmbientShouldPlayBeforeBackground) {
      _wishAmbientShouldPlayBeforeBackground = false;
      unawaited(startWishTreeAmbient());
    }
  }
}
