/// 收藏箱 / 愿望池的「愿望蛋展示架」（玄参 2026-12-01 拍板：卡片列表 → 展示架）。
///
/// ## 定位
/// 弹窗骨架 / 顶部说明 / 限高 / 定宽全部留在 `wish_tree_page.dart` 的
/// `_openListDialog`，本文件只负责**内容区**：一排排愿望蛋 + 每行下方一条搁板。
/// 美术按玄参拍板先用现有奶油卡风格垫底（不改 pubspec）：
///  · 奶油色底板 + 圆角描边（与 `creamCardDecoration` 同一色系）；
///  · 每行一条真实木隔板图（`assets/wish_tree/wish_shelf_plank.png`），
///    按内容宽等比算高并钳在 36~64pt；缺图时回退原纯色细条（测试宿主照常跑）；
///  · 蛋图复用 `WishTreeArt.eggWish / eggGrowing / eggDone`，选图由页面层经
///    `wishTreeFaceOf → wishTreeEggOf → wishTreeEggAssetOf` 纯函数链算好后传入
///    （与树上场景同一口径，本组件不读 provider、不写任何状态机）。
///
/// ## 布局（玄参 2026-12-01 第二轮 iPad 13 反馈）
/// **列数恒为 3**（[kWishShelfColumns]）：`LayoutBuilder` 只用来取真实内容宽
/// 计算格宽，绝不再按宽度自适应列数。蛋按传入列表顺序从左往右、从上往下
/// 逐行填充，每行 `Row(mainAxisAlignment: MainAxisAlignment.start)` —— 不满行
/// 也贴左，槽位固定不漂（「不要随机 / 不要从中间开始」）。格宽随屏变化：
/// iPhone 内容宽 294 → 格宽 98、蛋图 82；iPad 内容宽 552 → 格宽 184、
/// 蛋图触顶 108（钳在 72~108，明显大于旧版 52）。
/// 条数无上限（池 / 箱可攒 20+）：传 [maxHeight] 时本组件自己持有
/// `SingleChildScrollView`，蛋在架子内部滚动，绝不把弹窗无限撑开；不传时
/// 由调用方（整页分段）的外层滚动容器负责滚动。
///
/// ## 文案纪律
/// 本文件不硬编码任何 CJK：愿望原文、🎗 标签、🌟/🤝 来源语义、取回按钮
/// 文案全部由页面从 ARB 取好经参数传入。
library wish_shelf;

import 'package:flutter/material.dart';

/// 展示架根节点 Key（widget 测试用：有蛋时命中一个带 RenderObject 的盒）。
const Key kWishShelfKey = Key('wish_shelf');

/// 展示架内部滚动容器 Key（几何测试用：证明长列表在架子内部滚动）。
const Key kWishShelfScrollKey = Key('wish_shelf_scroll');

/// 展示架**固定列数**（玄参 2026-12-01 第二轮：「一排 6 个太多……一排就放 3-4
/// 个吧；而且需要固定好位置，从左往右，从上往下，不要随机分配」）。
/// 取区间下限 3 并由主理人拍板：任何屏宽都是 3 列，格宽随屏变但槽位不变。
/// 测试钉死本常量，任何回退到自适应 / 4 列都会红。
const int kWishShelfColumns = 3;

/// 展示架内蛋图尺寸下界（iPhone 窄屏也不小于此值）。
const double kWishShelfEggMinSize = 72;

/// 展示架内蛋图尺寸上界（iPad 宽屏不无限放大，留白仍像货架）。
const double kWishShelfEggMaxSize = 108;

/// 展示架上单颗蛋的纯展示数据。
///
/// 与树上 [WishEgg]（`wish_tree_scene.dart`）同构但多了展示架专属槽位：
/// 🎗 标签、🌟/🤝 来源徽标、取回按钮。所有文案由调用方传入（ARB 单点）。
class WishShelfEgg {
  const WishShelfEgg({
    required this.id,
    required this.asset,
    required this.label,
    required this.onTap,
    this.key,
    this.textKey,
    this.taggedLabel,
    this.badgeEmoji,
    this.badgeLabel,
    this.badgeKey,
    this.restoreLabel,
    this.onRestore,
    this.restoreKey,
    this.highlight = false,
  });

  /// 愿望 id（生成蛋图 / 文本 / 按钮的稳定 key 后缀）。
  final String id;

  /// 蛋图路径（页面层三态选图纯函数的产物）。
  final String asset;

  /// 愿望原文：同时作为无障碍语义标签与蛋下文字。
  final String label;

  /// 点蛋 → 页面层 `_openDetail(wish, t)`（既有详情卡，入口一字不改）。
  final VoidCallback onTap;

  /// 整颗蛋的热区 key（页面层可传 `Key('wish_shelf_egg_<id>')`）。
  final Key? key;

  /// 蛋下文字 key（收藏箱沿用 `wish_collection_text_<id>`、愿望池沿用
  /// `wish_pool_text`，保证既有 QA 断言不回归）。
  final Key? textKey;

  /// 🎗 标签文案（仅 `isTagged` 时由页面传入，如 `t.wishTreeTagRibbon`）。
  final String? taggedLabel;

  /// 愿望池来源徽标 emoji（🌟 自己做到 / 🤝 家长帮忙）。
  final String? badgeEmoji;

  /// 来源徽标的语义 / Tooltip 文案（ARB 取好）。
  final String? badgeLabel;

  /// 来源徽标 key（`wish_pool_self_badge` / `wish_pool_parent_badge`）。
  final Key? badgeKey;

  /// 取回按钮文案（仅收藏箱传入，`t.wishRestoreFromBox`）。
  final String? restoreLabel;

  /// 取回回调：页面层 `_restore(wish, t)` —— 额度满仍可点，由页面弹引导。
  final VoidCallback? onRestore;

  /// 取回按钮 key（沿用 `wish_collection_restore_<id>`）。
  final Key? restoreKey;

  /// 「历史今日 · 看看它」跳转高亮（纯视觉描边）。
  final bool highlight;
}

/// 公开可复用的蛋图组件：素材缺失时用彩色圆形 + egg 图标兜底（不空白）。
///
/// 与 `wish_tree_scene.dart::_EggSlot` 的 errorBuilder 同一口径，抽成公开件
/// 供展示架与将来其它蛋载体复用；不做新美术、不碰 pubspec。
class WishShelfEggImage extends StatelessWidget {
  const WishShelfEggImage({
    super.key,
    required this.asset,
    this.size = 88,
  });

  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            color: Color(0xFFFFF3C4),
            shape: BoxShape.circle,
          ),
          // 兜底蛋图标同比放大，素材缺失时也不回到 52 时代的「小蛋」。
          child: Icon(
            Icons.egg,
            size: (size * 0.54).roundToDouble(),
            color: const Color(0xFFC58A00),
          ),
        ),
      );
}

/// 愿望蛋展示架。
///
/// [maxHeight] 非空时架子自身滚动（弹窗形态）；为空时由外层滚动（整页形态）。
/// [emptyText] / [emptyKey] 沿用既有 ARB 文案与空态 key，空架子不画搁板。
class WishShelf extends StatelessWidget {
  const WishShelf({
    super.key,
    required this.eggs,
    required this.emptyText,
    required this.emptyKey,
    this.maxHeight,
  });

  final List<WishShelfEgg> eggs;
  final String emptyText;
  final Key emptyKey;
  final double? maxHeight;

  /// 列间距（格与格之间的水平空隙）；行间距由搁板下方的 margin 承担。
  static const double spacing = 8;

  /// 木隔板原图宽高比（3904 / 640 = 6.1），按内容宽等比算搁板高度。
  static const double plankAssetAspectRatio = 3904 / 640;

  /// 搁板高度下界（pt）：窄屏也像一块木板而非细线。
  static const double plankHeight = 36;

  /// 搁板高度上界（pt）：iPad 等比算出的 90pt 会挤占蛋空间，故封顶。
  static const double plankMaxHeight = 64;

  /// 按真实内容宽算搁板高度：iPhone 294/6.1≈48，iPad 552/6.1≈90→64。
  /// 纯函数，便于双端尺寸口径复算；素材缺失兜底也用同一高度。
  static double plankHeightOf(double contentWidth) =>
      (contentWidth / plankAssetAspectRatio)
          .clamp(plankHeight, plankMaxHeight)
          .toDouble();

  /// 木隔板素材（玄参 2026-12-01 交付；PNG 原图 3904×640，两端圆角、正面
  /// 散布星星 / 彩虹 / 爱心）。测试宿主没有 asset bundle，加载失败时沿用原
  /// 纯色细条兜底（见 build 内 Image.asset 的 errorBuilder），美术永不阻塞测试。
  static const String plankAsset = 'assets/wish_tree/wish_shelf_plank.png';

  /// 蛋图所在白色卡片的四边内边距。
  static const double cellInnerPadding = 4;

  /// 无界宽兜底（整页形态下外层不是 tight 宽时按 iPhone 内容宽算）。
  static const double fallbackWidth = 294;

  /// 按真实内容宽计算固定 [kWishShelfColumns] 下的单格宽度。
  ///
  /// iPhone 294 → 98；iPad 552 → 184。格内左右各留 [spacing]/2 作视觉间隙，
  /// 故相邻白卡实际间隔 = [spacing]。纯函数，便于单测钉死「列数恒 3、
  /// 格宽随屏变」。
  static double cellWidthOf(double contentWidth) =>
      contentWidth / kWishShelfColumns;

  /// 按格宽计算蛋图边长：扣掉格外间隙 + 白卡内边距后钳在
  /// [kWishShelfEggMinSize] ~ [kWishShelfEggMaxSize]。
  /// iPhone 98−16=82；iPad 184−16=168 → 触顶 108。
  static double eggSizeOf(double cellWidth) =>
      (cellWidth - spacing - cellInnerPadding * 2)
          .clamp(kWishShelfEggMinSize, kWishShelfEggMaxSize)
          .toDouble();

  @override
  Widget build(BuildContext context) {
    if (eggs.isEmpty) {
      return Padding(
        key: emptyKey,
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            emptyText,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: Color(0xFF8A7A66)),
          ),
        ),
      );
    }

    // 奶油色底板 + 木色搁板：纯 Flutter widget 垫底，零新增图片素材。
    final Widget panel = Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6E4),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEAD7B2)),
      ),
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : WishShelf.fallbackWidth;
          // 🔴 列数恒 3：不再按宽度自适应，槽位不随屏宽 / 蛋数漂移。
          const int columns = kWishShelfColumns;
          final double cellWidth = WishShelf.cellWidthOf(width);
          final double eggSize = WishShelf.eggSizeOf(cellWidth);
          final double shelfPlankHeight = WishShelf.plankHeightOf(width);
          final List<Widget> rows = <Widget>[];
          for (int start = 0; start < eggs.length; start += columns) {
            final int rowIndex = rows.length ~/ 2;
            final int end =
                start + columns > eggs.length ? eggs.length : start + columns;
            final List<WishShelfEgg> rowEggs = eggs.sublist(start, end);
            rows.add(
              Row(
                key: Key('wish_shelf_row_$rowIndex'),
                // 🔴 不满行也贴左：这是「不要从中间开始 / 位置排好」的核心。
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final WishShelfEgg egg in rowEggs)
                    SizedBox(
                      width: cellWidth,
                      child: _ShelfEggCell(egg: egg, eggSize: eggSize),
                    ),
                ],
              ),
            );
            // 每行蛋下方一条真实木隔板（一行一条，key 带行号便于测试计数）。
            // 图在下、蛋在上：Row 先入列表，搁板后入列表，层级不变。
            rows.add(
              Container(
                key: Key('wish_shelf_plank_$rowIndex'),
                height: shelfPlankHeight,
                margin: const EdgeInsets.only(bottom: 14),
                child: Image.asset(
                  WishShelf.plankAsset,
                  width: width,
                  height: shelfPlankHeight,
                  fit: BoxFit.fill,
                  // 测试宿主无 asset bundle ⇒ 回退原纯色细条（同 key / 同高 / 同 margin）。
                  errorBuilder: (BuildContext _, Object __, StackTrace? ___) =>
                      Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFFC89B6C),
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          );
        },
      ),
    );

    final double? height = maxHeight;
    if (height == null) {
      return Container(key: kWishShelfKey, child: panel);
    }
    return SizedBox(
      key: kWishShelfKey,
      height: height,
      child: SingleChildScrollView(
        key: kWishShelfScrollKey,
        child: panel,
      ),
    );
  }
}

/// 单个蛋格：蛋图（可点进详情）+ 原文 + 🎗 / 来源徽标 + 取回按钮。
///
/// 取回按钮与蛋热区是**兄弟节点**而非嵌套：点按钮只走 `_restore`，
/// 绝不误触蛋的详情 onTap。
class _ShelfEggCell extends StatelessWidget {
  const _ShelfEggCell({required this.egg, required this.eggSize});

  final WishShelfEgg egg;

  /// 展示架按格宽算出的蛋图边长（见 [WishShelf.eggSizeOf]）。
  final double eggSize;

  @override
  Widget build(BuildContext context) {
    final bool hasRestore = egg.restoreLabel != null && egg.onRestore != null;
    return Padding(
      // 左右各半个 spacing ⇒ 相邻白卡间隔 = spacing，仍保持 Row 恰 3 个 child。
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(WishShelf.cellInnerPadding),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFDF6),
              borderRadius: BorderRadius.circular(18),
              border: egg.highlight
                  ? Border.all(color: const Color(0xFFE8A600), width: 2)
                  : null,
            ),
            child: Semantics(
              button: true,
              label: egg.label,
              child: GestureDetector(
                key: egg.key ?? Key('wish_shelf_egg_${egg.id}'),
                onTap: egg.onTap,
                child: WishShelfEggImage(
                  key: Key('wish_shelf_egg_image_${egg.id}'),
                  asset: egg.asset,
                  size: eggSize,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            egg.label,
            key: egg.textKey ?? Key('wish_shelf_text_${egg.id}'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF5A4321),
            ),
          ),
          if (egg.taggedLabel != null && egg.taggedLabel!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '🎗 ${egg.taggedLabel}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFFC2185B),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          if (egg.badgeEmoji != null && egg.badgeLabel != null)
            Semantics(
              label: egg.badgeLabel,
              child: Tooltip(
                message: egg.badgeLabel,
                excludeFromSemantics: true,
                child: Text(
                  egg.badgeEmoji!,
                  key: egg.badgeKey,
                  style: const TextStyle(fontSize: 17),
                ),
              ),
            ),
          if (hasRestore)
            SizedBox(
              height: 32,
              child: TextButton(
                key: egg.restoreKey ?? Key('wish_shelf_restore_${egg.id}'),
                onPressed: egg.onRestore,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  egg.restoreLabel!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF8D6E00),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
