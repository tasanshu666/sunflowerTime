/// 孩子端「我的」页头像（**C90-C**，玄参 2026-10-18 拍板；**C91 美化修订**）。
///
/// 口径：
///  · 默认头像 = **阳光 UI**（`assets/rewards/sunlight.png`）；点头像弹选择面板；
///  · 面板选项 = 阳光 + 全部植物物种；**当前孩子已种植过**的物种（plants 表按
///    当前 childId 的 distinct speciesId，由仓储层过滤）可选；未种植的物种
///    **置灰 + 小锁图标但可点** —— 点击提示 [kChildAvatarLockedHint]
///    （「种下这种植物后可以选它当头像」），绝不可静默无反应（C62 纪律）；
///  · 选择结果跟孩子档案存（`child_profiles.avatar`，v29 列），切孩子各用各的；
///  · 植物头像渲染用该物种代表性立绘（成株/盛开帧 → 商店卡图回退链，复用
///    [SpeciesPreviewArt] 的五级回退），缺失时回退内置花卉图标。
///
/// ## C91 修订（玄参平板真机反馈：底部抽屉 → 屏幕居中独立卡片）
///  · 弹层从 `showModalBottomSheet` 底部抽屉改为 **`showDialog` 屏幕居中卡片**；
///  · 视觉对齐 App 视觉语言：米色底 / 阳光金强调（`kChildAvatarGold`）/ 大圆角
///    24 / 柔阴影 / 孩子友好字号（标题 20、选项名 13）与更大触点（68pt 选项格）；
///  · 功能零变化：阳光 + 全物种网格、已种可选、未种置灰加锁可点提示；
///  · 稳定 Key 纪律照旧：卡片 `child_avatar_dialog`、选项
///    `avatar_option_<value>`（测试经 ValueKey 定位）。
///
/// ## C91 二轮修订（玄参 iOS 模拟器反馈：网格不对称）
///  · 折行策略从 `Wrap`（按屏宽自适应，平板 3+3+1、窄屏手机 2 列，行结构漂移）
///    改为**固定每行恰 3 个**的手工切块网格，每行（含不满一行的尾行）**水平居中**
///    （7 条 = 3+3+1，尾行 1 个居中）；平板与手机行结构、条目尺寸、间距完全一致；
///  · 条目格 84 → 72pt（间距 10）：320pt 最窄视口下 3×72+2×10=236 ≤ 可用
///    288（320 − 弹窗水平内边距 2×16），恰容纳一行 3 个；触点 ≥44pt 纪律照旧。
///
/// ## 2026-12-01 修订（玄参：「弹窗好大啊，缩小一些，超过的部分右侧加滑块」）
///  · 卡头 44→36 / 20→17 / 13→12、头像圆 68→52、行距 12→8、卡内边距收窄、
///    卡宽上限 420→340；选项格外框宽仍是 72（测试钉死且触点 ≥44pt）；
///  · 卡片限高视口 0.66，网格 `Flexible` + `RawScrollbar`（与卡背故事同款），
///    物种增至 15（16 项 / 6 行）后超出部分可在右侧滑块辅助下滚动。
///
/// ## 2026-12-01 二轮返工（玄参 iPad 真机反馈：上一版「又细又长」方向错了）
///  · **展示状态不缩小**：头像圆恢复 68、SpeciesPreviewArt 46、字号 13、
///    卡头 40/19/13；「变短」改由「限高 + 列数自适应」承担，不再牺牲头像大小；
///  · **卡片适配机型**：宽度 `cardWidthOf`(屏宽−32, 钳 280~560)，iPad 放到 560；
///    高度 `cardHeightOf`(min(440, 屏高×0.70))，不再按屏高 0.66 撑满；
///  · **列数自适应** `columnsOf`：窄屏 3 / 中屏 4 / 宽屏 iPad 5 —— 16 项在
///    iPad = 5+5+5+1 四行、手机仍 3 列六行；每行水平居中；
///  · 网格 `Flexible` + `RawScrollbar` + 同一 `ScrollController`（dispose 释放）、
///    16 个稳定 key / 3 列之外的一切点击·落库·锁定链路全部不变。
///
/// ## 2026-12-01 三轮返工（玄参 iPad 实机截图反馈：一排 5 个头像太小、要跟
/// iPhone 一致）
///  · **列数恒 3**：`columnsOf` 不再随机型自适应（4/5 列口径作废），iPad 与
///    iPhone 一排都放 3 个，16 项 = 3+3+3+3+3+1 六行；
///  · **头像放大**：选项格 `optionWidthOf` 按卡宽 3 等分、钳 72~96 —— 宽屏
///    （iPhone 17 / iPad）格 96、头像圆 68→**92**、立绘 46→**66**；最窄屏仍 ≥72；
///  · **iPad 卡片再加高**：`cardHeightOf` 屏宽 ≥600 时上限 440→**660**（再加
///    一半），手机维持 440 不变（玄参已验收）；卡宽封顶 560→**400**（3 列大
///    头像自然宽，再宽只留空边）；
///  · 滑块 / 内部滚动 / 稳定 key / 点击落库链路照旧。
library child_avatar;

import 'package:flutter/material.dart';
import 'package:sunflower_time/core/i18n/l10n_scope.dart';
import 'package:sunflower_time/l10n/generated/app_localizations.dart';

import 'package:sunflower_time/core/constants/prd_params.dart';
import 'package:sunflower_time/domain/entities/enums.dart';
import 'package:sunflower_time/domain/entities/plant_species.dart';
import 'package:sunflower_time/presentation/child/widgets/plant_artwork.dart';
import 'package:sunflower_time/core/i18n/species_l10n.dart';

/// 头像圆形底色（奶油底，与 App 奶油/阳光风同源）。
const Color kChildAvatarBg = Color(0xFFFFF6DE);

/// 阳光金强调色（C91 卡片视觉主色：标题 / 选中描边 / 勾标，与商店卡同源）。
const Color kChildAvatarGold = Color(0xFFF6C445);

/// 阳光金的深色文字变体（标题文字用，保证米色底上对比度）。
const Color kChildAvatarGoldDeep = Color(0xFF8D6E00);

/// 头像选择卡片底色（米色，比纯白柔和、与奶油头像底同族）。
const Color kChildAvatarCardBg = Color(0xFFFFF9EC);

/// 圆形头像视图：[avatar] = [kChildAvatarSun] → 阳光图；否则视为物种 id →
/// 该物种代表性立绘（成株/盛开帧优先，[SpeciesPreviewArt] 五级回退）。
class ChildAvatarView extends StatelessWidget {
  const ChildAvatarView({super.key, required this.avatar, this.radius = 36});

  /// 头像取值：[kChildAvatarSun]（阳光）或植物物种 id。
  final String avatar;

  /// 圆半径。
  final double radius;

  @override
  Widget build(BuildContext context) {
    final bool isSun = avatar == kChildAvatarSun;
    return CircleAvatar(
      radius: radius,
      backgroundColor: kChildAvatarBg,
      child: ClipOval(
        child: SizedBox(
          width: radius * 2,
          height: radius * 2,
          child: isSun
              ? Image.asset(
                  // 阳光 UI（玄参指定用现有阳光图标素材）；缺图回退内置太阳。
                  'assets/rewards/sunlight.png',
                  fit: BoxFit.contain,
                  errorBuilder: (BuildContext _, Object __, StackTrace? ___) =>
                      Icon(Icons.wb_sunny,
                          size: radius, color: kChildAvatarGold),
                )
              : SpeciesPreviewArt(
                  species: PlantSpecies(
                    id: avatar,
                    name: avatar,
                    rarity: Rarity.common,
                    baseCostHigh: 0,
                    baseCostLow: 0,
                    growthHoursPerStage: 0,
                  ),
                  size: radius * 2,
                ),
        ),
      ),
    );
  }
}

/// 头像选择卡片（点头像弹出，**C91：屏幕居中 Dialog 卡片**）：阳光 + 物种网格；
/// 已种植可选、未种植置灰加锁可点提示。
///
/// 卡片**只做收集**：点可选项 `pop` 回物种 id（或 [kChildAvatarSun]），
/// 落库与刷新由调用方（`child_profile_page`）完成；锁定项在卡片内提示后**留在卡片**。
Future<String?> showChildAvatarPickerDialog(
  BuildContext context, {
  required String currentAvatar,

  /// 当前孩子已种植过的物种 id 集合（仓储层按 childId 过滤后派生）。
  required Set<String> plantedSpeciesIds,

  /// 全部候选物种（静态物种表，决定展示顺序与名称）。
  required List<PlantSpecies> species,
}) {
  return showDialog<String>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    // i18n（B1）：弹窗 builder 上下文在页级 scope 之外 → 内容自带 L10nScope，
    // 页内文案经内部上下文取用（不依赖宿主挂 delegates）。
    builder: (BuildContext dialogCtx) {
      return L10nScope(
        child: Builder(builder: (BuildContext ctx) {
          final AppLocalizations l10n = AppLocalizations.of(ctx);
          // 🔴 三轮：选项格随卡宽自适应（72~96），头像同步放大 —— iPad 与
          // iPhone 一排都是 3 个，但 iPad 屏宽足够时格子放到 96（头像圆 92）。
          final double optW = AvatarPickerCardMetrics.optionWidthOf(
              AvatarPickerCardMetrics.cardWidthOf(
                  MediaQuery.sizeOf(ctx).width));
          final double artSize = optW - 30;
          // 🔴 C91 二轮：固定每行 3 个的对称网格 —— 全部候选（阳光 + 物种）先
          // 收集成一维列表，下方按 3 个一行切块渲染（每行居中，尾行不满也居中）。
          final List<Widget> options = <Widget>[
            _AvatarOption(
              key: const ValueKey<String>('avatar_option_$kChildAvatarSun'),
              width: optW,
              artSize: artSize,
              value: kChildAvatarSun,
              label: l10n.shared_sunlight,
              selected: currentAvatar == kChildAvatarSun,
              locked: false,
              onTap: () => Navigator.of(dialogCtx).pop(kChildAvatarSun),
              child: Image.asset(
                'assets/rewards/sunlight.png',
                fit: BoxFit.contain,
                errorBuilder: (BuildContext _, Object __, StackTrace? ___) =>
                    Icon(Icons.wb_sunny,
                        size: artSize * 0.6, color: kChildAvatarGold),
              ),
            ),
            for (final PlantSpecies s in species)
              _AvatarOption(
                key: ValueKey<String>('avatar_option_${s.id}'),
                width: optW,
                artSize: artSize,
                value: s.id,
                label: speciesNameOr(s.id, s.name, l10n),
                selected: currentAvatar == s.id,
                // 🔴 置灰 + 锁但**可点**：点了提示，不静默（C62 纪律）。
                locked: !plantedSpeciesIds.contains(s.id),
                onTap: () => Navigator.of(dialogCtx).pop(s.id),
                onLockedTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10nOf(context).prd_avatar_locked_hint),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                child: SpeciesPreviewArt(species: s, size: artSize),
              ),
          ];
          return Dialog(
            backgroundColor: Colors.transparent,
            // 320pt 最窄视口下给 3 列网格留足宽度（卡内再留 2×16）。
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: _AvatarPickerCard(
              title: l10n.child_avatar_pick,
              hint: l10n.child_avatar_hint,
              options: options,
            ),
          );
        }), // Builder builder 闭包 + Builder
      ); // L10nScope
    },
  );
}

/// 头像选择卡片的**有状态宿主**：只为了持有网格 [ScrollController] 并在卡片
/// 销毁时释放（照抄 `garden_page` 的 `_storyScrollCtrl + RawScrollbar` 惯例）。
///
/// 2026-12-01（玄参反馈「弹窗好大、太长」）：卡头 / 选项 / 行距整体缩小，
/// 容器按视口高 0.66 限高，超出的行在内部滚动且右侧常驻滑块；3 列、尾行居中、
/// 稳定 Key 与点击 / 落库链路一律不变。
class _AvatarPickerCard extends StatefulWidget {
  const _AvatarPickerCard({
    required this.title,
    required this.hint,
    required this.options,
  });

  final String title;
  final String hint;
  final List<Widget> options;

  @override
  State<_AvatarPickerCard> createState() => _AvatarPickerCardState();
}

/// 头像选择卡片的机型自适应尺寸度量（公开便于 QA 双端测试钉死口径）。
///
/// 玄参 2026-12-01 三轮反馈（iPad 实机截图）：iPad 必须**跟 iPhone 保持一致
/// 一排 3 个**、头像放大、卡片高度在上限 440 基础上**再加一半（→660）**。
/// 四个纯函数是唯一真源。
class AvatarPickerCardMetrics {
  const AvatarPickerCardMetrics._();

  /// 卡片最大宽度：窄屏按屏宽收缩，宽屏放到 400 封顶 —— 3 列大头像的自然
  /// 宽度（3×96 + 间距 20 + 卡内 padding 32 ≈ 340），再宽只会留大片空边。
  static double cardWidthOf(double screenWidth) =>
      (screenWidth - 32).clamp(280.0, 400.0).toDouble();

  /// 卡片最大高度：手机维持 440 上限不变（玄参已验收「iPhone 可以了」）；
  /// 屏宽 ≥600（iPad）放到 **660**（= 440 × 1.5，玄参三轮「再加一半」）。
  /// 小屏按屏高 ×0.70 收缩，保证不超出可用视口。
  static double cardHeightOf(double screenHeight, double screenWidth) {
    final double cap = screenWidth >= 600 ? 660.0 : 440.0;
    final double h = screenHeight * 0.70;
    return h > cap ? cap : h;
  }

  /// 列数恒 **3**（玄参三轮「iPad 跟 iPhone 保持一致，一排就放 3 个」；
  /// 二轮的 4/5 列自适应口径作废）。参数保留以兼容既有调用点。
  static int columnsOf(double cardWidth) => 3;

  /// 选项格宽度：按卡片可用宽 3 等分，钳 **72~96**（玄参三轮「头像放大一些，
  /// 太小了」——96 格比原 72 放大 33%，头像圆 68→92）。
  /// 可用宽 = 卡宽 − 卡内左右 padding 32 − 网格滚动区左右留白 10 −
  /// 选项 Row 内每项左右各 5 的 Padding（3 项共 30）。
  static double optionWidthOf(double cardWidth) =>
      ((cardWidth - 32 - 10 - 30) / 3).clamp(72.0, 96.0);
}

class _AvatarPickerCardState extends State<_AvatarPickerCard> {
  /// 网格滚动控制器（与 `SingleChildScrollView` 共用，供 RawScrollbar 读位置）。
  final ScrollController _gridScrollCtrl = ScrollController();

  @override
  void dispose() {
    _gridScrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.sizeOf(context);
    final double cardWidth = AvatarPickerCardMetrics.cardWidthOf(screen.width);
    final int columns = AvatarPickerCardMetrics.columnsOf(cardWidth);
    final double maxCardHeight =
        AvatarPickerCardMetrics.cardHeightOf(screen.height, screen.width);
    return Container(
      // 🔴 稳定 Key：测试定位弹层子树（锁定图标数 / 打勾 / 收起断言）。
      key: const ValueKey<String>('child_avatar_dialog'),
      constraints: BoxConstraints(maxWidth: cardWidth, maxHeight: maxCardHeight),
      decoration: BoxDecoration(
        color: kChildAvatarCardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x2E000000),
            blurRadius: 28,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          // stretch：让网格区吃满卡内宽，行中心才与弹窗中心严格重合（位置断言）。
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // 卡头：阳光金圆徽 + 标题（玄参二轮「别缩小展示状态」⇒ 恢复孩子友好尺寸）。
            Center(
              child: Column(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: kChildAvatarGold,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.emoji_emotions,
                        color: Colors.white, size: 24),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: kChildAvatarGoldDeep,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.hint,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.brown.shade400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // 🔴 列数恒 3（columnsOf，三轮拍板「iPad 跟 iPhone 保持一致」），
            // 每行（含尾行）水平居中；16 项 = 3+3+3+3+3+1 六行。
            // 超出卡片限高的部分在网格内部滚动，右侧常驻滑块与
            // garden_page 的卡背故事同一写法（同一 controller + thumbVisibility）。
            Flexible(
              child: RawScrollbar(
                controller: _gridScrollCtrl,
                thumbVisibility: true,
                thickness: 3.5,
                radius: const Radius.circular(2),
                child: SingleChildScrollView(
                  controller: _gridScrollCtrl,
                  // 左右对称留白：行中心不被右侧滑块顶偏，仍与弹窗中心重合。
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Column(
                    children: <Widget>[
                      for (int rowStart = 0;
                          rowStart < widget.options.length;
                          rowStart += columns) ...<Widget>[
                        if (rowStart > 0) const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            for (
                                int i = rowStart;
                                i < rowStart + columns &&
                                    i < widget.options.length;
                                i++)
                              Padding(
                                // 相邻条目间距 = 5 + 5 = 10（首尾各让 5，整行仍居中）。
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5),
                                child: widget.options[i],
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 卡片里的单个头像选项：圆图 + 名称；[locked] 时整格置灰 + 右下角小锁。
///
/// 点击路由：可选 → [onTap]（收卡片交宿主落库）；锁定 → [onLockedTap]
///（提示，留在卡片）。**onTap 恒非空**（锁定项也必须可点，绝不静默）。
class _AvatarOption extends StatelessWidget {
  const _AvatarOption({
    super.key,
    required this.value,
    required this.label,
    required this.selected,
    required this.locked,
    required this.onTap,
    this.onLockedTap,
    required this.child,
    required this.width,
    required this.artSize,
  });

  final String value;
  final String label;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;

  /// 锁定项点击回调（可选时忽略）。
  final VoidCallback? onLockedTap;
  final Widget child;

  /// 选项格外框宽（`AvatarPickerCardMetrics.optionWidthOf`，72~96）。
  final double width;

  /// 头像内立绘尺寸（随 [width] 放大：`width − 30`）。
  final double artSize;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final double circle = width - 4;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: locked ? onLockedTap : onTap,
      child: SizedBox(
        // 选项格外框宽随机型自适应（72~96，触点 ≥44pt 纪律照旧）。三轮反馈
        // 「头像放大一些」⇒ 头像圆 68→92（宽屏）/ 68→71（最窄屏），立绘同比放大。
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Container(
                  width: circle,
                  height: circle,
                  decoration: BoxDecoration(
                    color: kChildAvatarBg,
                    borderRadius: BorderRadius.circular(circle / 4),
                    // 选中 → 阳光金描边；未选 → 极浅描边让格子有边界感。
                    border: Border.all(
                      color: selected
                          ? kChildAvatarGold
                          : Colors.brown.withValues(alpha: 0.10),
                      width: selected ? 2.5 : 1,
                    ),
                  ),
                  child: Opacity(
                    opacity: locked ? 0.35 : 1.0,
                    child: Padding(
                      padding: const EdgeInsets.all(7),
                      child: child,
                    ),
                  ),
                ),
                if (locked)
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.lock_outline,
                        size: 15,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ),
                if (selected)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_circle,
                          size: 19, color: kChildAvatarGold),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                color: locked ? Colors.grey.shade400 : cs.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
