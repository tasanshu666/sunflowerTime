/// 植物外观组件（渲染层抽象，2026-09-22 玄参大人拍板）。
///
/// ## 目的
/// 植物当前只是「卡片 + Material 图标」，美术资源到位后需要**不改动任何调用方代码**
/// 就能替换成正式插画。本组件把「植物长什么样」从 [PlantCard] 里彻底抽离。
///
/// ## 美术资源命名规范（**五级**回退，美术只需按规范丢图，代码零改动）
/// 资源根目录 `assets/plants/`，**按物种分子目录存放**（2026-10-08 玄参拍板：
/// 平铺后图一多没法区分），按「物种_阶段_状态」命名，从最精确往回找；
/// **物种级（①–③）恒在通用级（④–⑤）之前**，故已交付的物种图始终优先命中、行为不变：
/// ```
/// ① assets/plants/{dir}/{speciesId}_{stage}_{status}.webp   物种·最精确，用于特殊状态
/// ② assets/plants/{dir}/{speciesId}_{stage}.webp            物种·该阶段
/// ③ assets/plants/{dir}/{speciesId}.webp                    物种·通用
/// ④ assets/plants/shared/shared_{stage}_{status}.webp       通用·该阶段·该状态（跨物种兜底）
/// ⑤ assets/plants/shared/shared_{stage}.webp                通用·该阶段（跨物种兜底）
/// ⑥ 以上都没有 → 回退到内置自绘简笔（[PlantPlaceholderArt]）
/// ```
/// ⚠️ 扩展名是 **`.webp`**（2026-11-25 装包瘦身批：131.7 MB PNG → 25.7 MB WebP q95，
/// 画布尺寸与 alpha 通道零变化，管线 `tools/convert_assets_webp.py`；原 PNG 备份在
/// `assets/_originals/png_webp_batch_2026_11/`，不进包）。画布尺寸口径不变
/// （向日葵 1200×2000 legacy / 其余 1440×2000 归一化），见 `garden_pot.dart`。
/// 其中：
/// - `{speciesId}` = `PlantSpecies.id`（现为 `species_sunflower` 等 15 种，见 `plant_seed.dart`）
/// - `{dir}` = 物种子目录 = `{speciesId}` 去掉 `species_` 前缀（如 `species_sunflower` → `sunflower`）
/// - `{stage}` = `seed` / `sprout` / `adult`
/// - `{status}` = `growing` / `bloomed` / `wilting` / `dead`
///
/// ## 物种中文名 ↔ 子目录对照（2026-10-08 建立，2026-11-30 增至 15 种；与 `docs/美术资源清单_花园植物.md` §0.8 同步）
///
/// | 中文名 | speciesId | 子目录 |
/// |---|---|---|
/// | 向日葵 | `species_sunflower` | `sunflower/` |
/// | 番茄 | `species_tomato` | `tomato/` |
/// | 草莓 | `species_strawberry` | `strawberry/` |
/// | 月光兰 | `species_moon_orchid` | `moon_orchid/` |
/// | 珊瑚岭兰 | `species_coral_orchid` | `coral_orchid/` |
/// | 翡翠绣球 | `species_jade_hydrangea` | `jade_hydrangea/` |
/// | 葡萄 | `species_grape` | `grape/`（F151，精英档） |
/// | 玫瑰 | `species_rose` | `rose/`（F153，普通档） |
/// | 荷花 | `species_lotus` | `lotus/`（2026-11-08，精英档） |
/// | 蓝莓 | `species_blueberry` | `blueberry/`（2026-11-08，普通档） |
/// | 大王花 | `species_rafflesia` | `rafflesia/`（2026-11-20，精英档） |
/// | 火焰花 | `species_flame_flower` | `flame_flower/`（2026-11-30，普通档） |
/// | 地涌金莲 | `species_golden_lotus` | `golden_lotus/`（2026-11-30，精英档） |
/// | 仙人掌 | `species_cactus` | `cactus/`（2026-11-30，普通档） |
/// | 海葵草 | `species_anemone_grass` | `anemone_grass/`（2026-11-30，精英档，种子期水培） |
///
/// 说明：④/⑤ 的「通用级」（`shared_*`）供**跨物种共用的阶段图**使用 —— 种子期各物种
/// 形态相近，**全物种只出 3 张通用图**即可覆盖所有物种的种子期：
/// `shared/shared_seed.webp`（健康）/ `shared/shared_seed_wilting.webp`（枯萎）/ `shared/shared_seed_dead.webp`（死亡），
/// 无需任何 `species_*_seed*.webp`（见宪法 C20：种子阶段一律通用、禁止物种专属种子图）。
/// 物种级（①–③）仅用于幼苗 / 成株 / 开花，一旦存在优先命中、通用级仅兜底。
///
/// **种子阶段的水培特例（2026-11-30 玄参拍板 A 方案）**：水培物种的种子期改走
/// `shared/hydro_seed_{status}.webp` → `shared/hydro_seed.webp` 两张候选，**仍全部是
/// shared 级 3 张图**，没有引入任何物种专属种子图，宪法 C20 依旧成立；非水培物种
/// 候选链完全不变。白名单见 [_kAquaticSpeciesIds]。
///
/// 例：`assets/plants/sunflower/species_sunflower_adult_bloomed.webp`
/// 只要目录和文件名对上就会自动生效，新增植物/阶段都不需要改本文件。
///
/// 资源是否存在的判定走 [AssetManifest.loadFromAssetBundle]（读的是编译期生成的
/// `AssetManifest.bin`），结果按「物种_阶段_状态」缓存，整个进程只解析一次清单。
///
/// ⚠️ **不要用 `rootBundle.loadString('AssetManifest.json')`**：Flutter 3.7 起打包只产
/// `AssetManifest.bin`，`.json` 已不再生成 —— 2026-09-23 在 Flutter 3.44.7 实测：装到手机的
/// APK 里只有 `assets/flutter_assets/AssetManifest.bin`，flutter_tools 源码里也搜不到任何
/// `.json` 生成逻辑。读 `.json` 会抛异常 → 静默回退到自绘占位，表现为「美术图放进去了界面
/// 却没变化」，而且**不崩、不报错**，排查方向会完全跑偏（会误以为图错了/命名错了）。
library plant_artwork;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sunflower_time/domain/entities/enums.dart';
import 'package:sunflower_time/domain/entities/plant.dart';
import 'package:sunflower_time/domain/entities/plant_species.dart';

/// 种子阶段走水培盆的物种白名单。
///
/// 玄参 2026-11-30 拍板 A 方案：只有这几个物种（荷花 / 海葵草）的种子期改走
/// shared 级水培图，其余物种（含火焰花 / 地涌金莲 / 仙人掌）保持通用土培种子图，
/// C20「种子图全物种共用」不变。
const Set<String> _kAquaticSpeciesIds = <String>{
  'species_lotus',
  'species_anemone_grass',
};

/// 美术资源命名契约（**公开、纯函数、可单测**）。
///
/// 这是美术与代码之间**唯一的接口**：美术按 [forPlant] 生成的路径命名丢图，
/// 代码按同一份规则查找。此处是契约的唯一真源，改这里即改契约。
///
/// 为什么单独提成公开类：它此前埋在私有类里、没有任何测试保护，于是「读不到清单 →
/// 静默回退占位」这个缺陷能一直潜伏到美术真正出图才可能被发现。
class PlantArtCandidates {
  /// 纯静态命名空间，禁止实例化。
  PlantArtCandidates._();

  /// 候选路径（顺序即回退优先级，默认 5 条；**物种级恒在通用级之前**）：
  /// 物种级在 `assets/plants/{dir}/`（dir = speciesId 去 `species_` 前缀），
  /// 通用级在 `assets/plants/shared/`：
  /// `{物种}_{阶段}_{状态}` → `{物种}_{阶段}` → `{物种}`
  /// → `shared_{阶段}_{状态}` → `shared_{阶段}`，全不中则走自绘占位。
  ///
  /// [aquatic] 为 true 且处于种子阶段时，在两条通用土培候选**之前**插入水培候选
  /// `shared/hydro_seed_{status}.webp` → `shared/hydro_seed.webp`（共 7 条）。
  /// 默认 false，既有调用方与测试的行为零变化。
  static List<String> forPlant({
    required String speciesId,
    required String stage,
    required String status,
    bool aquatic = false,
  }) {
    // 目录名 = speciesId 去掉 `species_` 前缀（2026-10-08 目录重组，见类顶文档）。
    final String dir = speciesId.startsWith('species_')
        ? speciesId.substring('species_'.length)
        : speciesId;
    final List<String> candidates = <String>[
      'assets/plants/$dir/${speciesId}_${stage}_$status.webp',
      'assets/plants/$dir/${speciesId}_$stage.webp',
      'assets/plants/$dir/$speciesId.webp',
    ];
    if (aquatic && stage == 'seed') {
      candidates
        ..add('assets/plants/shared/hydro_seed_$status.webp')
        ..add('assets/plants/shared/hydro_seed.webp');
    }
    return candidates
      ..add('assets/plants/shared/shared_${stage}_$status.webp')
      ..add('assets/plants/shared/shared_$stage.webp');
  }

  /// 在 [assets]（资产清单里的全部资源路径）中按优先级找命中项；无命中返回 null。
  /// [aquatic] 透传给 [forPlant]（水培白名单的种子阶段候选，默认 false）。
  static String? resolve(
    Set<String> assets, {
    required String speciesId,
    required String stage,
    required String status,
    bool aquatic = false,
  }) {
    for (final String path in forPlant(
      speciesId: speciesId,
      stage: stage,
      status: status,
      aquatic: aquatic,
    )) {
      if (assets.contains(path)) return path;
    }
    return null;
  }
}

/// 资源清单缓存（懒加载，进程内只解析一次）。
class _PlantArtAssets {
  /// 资产清单里的全部资源路径（懒加载，进程内只解析一次）。
  static Set<String>? _allAssets;

  /// 已解析结果缓存：key = 「物种_阶段_状态」→ 命中的资源路径（null = 无资源，走占位）。
  static final Map<String, String?> _resolved = <String, String?>{};

  static Future<Set<String>> _loadManifest() async {
    final Set<String>? cached = _allAssets;
    if (cached != null) return cached;
    try {
      final AssetManifest manifest =
          await AssetManifest.loadFromAssetBundle(rootBundle);
      return _allAssets = manifest.listAssets().toSet();
    } catch (error) {
      // 清单读不到时不能崩，但**绝不能静默** —— 否则「美术资源不生效」会被
      // 误判成「图错了 / 命名错了」，白白浪费美术工时。
      debugPrint('[PlantArtwork] 资产清单读取失败，本次会话内美术资源不生效：$error');
      return _allAssets = const <String>{};
    }
  }

  /// 按三级回退规则解析资源路径；无资源返回 null（调用方改用自绘占位）。
  static Future<String?> resolve({
    required Plant plant,
    required PlantSpecies species,
  }) async {
    final String stage = plant.stage.name;
    final String status = plant.status.name;
    final String key = '${species.id}_${stage}_$status';

    final String? cached = _resolved[key];
    if (cached != null || _resolved.containsKey(key)) return cached;

    final Set<String> assets = await _loadManifest();
    return _resolved[key] = PlantArtCandidates.resolve(
      assets,
      speciesId: species.id,
      stage: stage,
      status: status,
      aquatic: _kAquaticSpeciesIds.contains(species.id),
    );
  }

  /// **按物种**解析「展示用」成株/开花图（无 Plant 实体的场景：种植弹窗选种卡）。
  ///
  /// 口径（玄参 2026-10-05「对应的植物替换为现有的成株或者开花的素材」）：按
  /// `{物种}_adult_bloomed` 起查（命中开花图最优）；缺失自然回退 `{物种}_adult`
  /// → `{物种}` → `shared_adult_*`（五级链见 [PlantArtCandidates]），全不中返回
  /// null（调用方走内置占位）。结果与 [resolve] 共用缓存。
  static Future<String?> resolveForSpecies({
    required String speciesId,
  }) async {
    final String key = 'species_preview_$speciesId';
    final String? cached = _resolved[key];
    if (cached != null || _resolved.containsKey(key)) return cached;

    final Set<String> assets = await _loadManifest();
    return _resolved[key] = PlantArtCandidates.resolve(
      assets,
      speciesId: speciesId,
      stage: 'adult',
      status: 'bloomed',
    );
  }
}

/// 物种预览图（**无 Plant 实体**的展示场景：种植弹窗选种卡，玄参 2026-10-05）。
///
/// 按 [_PlantArtAssets.resolveForSpecies] 取成株/开花素材；缺失回退内置花卉图标。
/// ⚠️ 图片必须显式尺寸盒子（loose 约束按原图逻辑尺寸布局必炸，2026-09-24 事故）。
class SpeciesPreviewArt extends StatelessWidget {
  const SpeciesPreviewArt({
    super.key,
    required this.species,
    this.size = 64,
  });

  /// 物种。
  final PlantSpecies species;

  /// 正方形边长。
  final double size;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _PlantArtAssets.resolveForSpecies(speciesId: species.id),
      builder: (BuildContext context, AsyncSnapshot<String?> snap) {
        final String? path = snap.data;
        if (path == null) {
          return SizedBox(
            width: size,
            height: size,
            child: Icon(Icons.local_florist,
                size: size * 0.55, color: const Color(0xFF7CB342)),
          );
        }
        return SizedBox(
          width: size,
          height: size,
          child: Image.asset(
            path,
            fit: BoxFit.contain,
            errorBuilder: (BuildContext _, Object __, StackTrace? ___) =>
                Icon(Icons.local_florist,
                    size: size * 0.55, color: const Color(0xFF7CB342)),
          ),
        );
      },
    );
  }
}

/// 植物外观（美术资源优先，缺失自动回退内置自绘简笔）。
///
/// 调用方只需传 [plant] / [species] / [size]，无需关心当前有没有美术资源：
/// 资源到位后自动切换，UI 代码不用动。
class PlantArtwork extends StatelessWidget {
  final Plant plant;
  final PlantSpecies species;

  /// 正方形边长。
  final double size;

  /// 状态色（用于占位底色；与卡片状态色保持一致）。
  final Color? tint;

  /// **随本阶段进度放大的幅度**（0 = 不放大）。
  ///
  /// 草地上用来让「浇一次水」看得见变化；实现方式是**从略小开始长到满格**
  /// （而非放大到超出画框），因此永远不会被圆形裁掉顶部花瓣：
  /// 进度 0 → 内边距最大，进度 1 → 内边距 0。
  final double growthScale;

  const PlantArtwork({
    super.key,
    required this.plant,
    required this.species,
    this.size = 44,
    this.tint,
    this.growthScale = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = plant.growthProgress.clamp(0.0, 1.0);
    // 进度越低，四周留白越多 → 视觉上「慢慢长大」。
    final double pad = size * growthScale * (1.0 - progress) / 2;
    return FutureBuilder<String?>(
      future: _PlantArtAssets.resolve(plant: plant, species: species),
      builder: (BuildContext context, AsyncSnapshot<String?> snap) {
        final String? path = snap.data;
        return Padding(
          padding: EdgeInsets.all(pad),
          child: path == null
              ? PlantPlaceholderArt(
                  plant: plant,
                  species: species,
                  size: size,
                )
              : // ⚠️ 必须给图片**显式尺寸盒子**（2026-09-24 溢出事故）：
                // Image.asset 不带 width/height 时按**原图逻辑尺寸**布局
                // （美术画布 1200×2000 @3x → 400×667pt）。在 loose 约束环境
                // （PlantCard 头部的 Row）里直接把面板撑爆 —— 模拟器实测
                // 「A RenderFlex overflowed by 870 pixels on the right」，
                // 黄黑警示条贯穿全屏。草地格子没炸只是因为外层恰好有 tight
                // SizedBox 兜住；凡是 loose 约束的调用方（PlantCard）必炸。
                // SizedBox(width: size, height: size) 在 tight 约束下会被
                // 外层覆盖（草地行为不变），在 loose 约束下提供安全上限。
                SizedBox(
                  width: size,
                  height: size,
                  child: Image.asset(
                    path,
                    fit: BoxFit.contain,
                    // 资源存在但解码失败时（坏图）不至于整页崩掉。
                    errorBuilder:
                        (BuildContext _, Object __, StackTrace? ___) =>
                            PlantPlaceholderArt(
                      plant: plant,
                      species: species,
                      size: size,
                    ),
                  ),
                ),
        );
      },
    );
  }
}

/// 内置自绘简笔植物（美术资源缺失时的占位）。
///
/// 刻意画得可辨识：按阶段区分高矮（种子 / 幼苗 / 成株），按状态调色（枯萎转褐、死亡转灰）。
/// 物种级形态：美术资源缺失时统一走此简笔（新物种不逐一自绘，形态差异由美术图承接）；
/// 原有「仙人掌 / 小雏菊」专属分支已随物种移除（2026-09-27 物种表改版）一并删除。
class PlantPlaceholderArt extends StatelessWidget {
  final Plant plant;
  final PlantSpecies species;
  final double size;

  const PlantPlaceholderArt({
    super.key,
    required this.plant,
    required this.species,
    required this.size,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _PlantPlaceholderPainter(
          speciesId: species.id,
          stage: plant.stage,
          status: plant.status,
        ),
      );
}

/// 简笔植物绘制器。
class _PlantPlaceholderPainter extends CustomPainter {
  final String speciesId;
  final PlantStage stage;
  final PlantStatus status;

  const _PlantPlaceholderPainter({
    required this.speciesId,
    required this.stage,
    required this.status,
  });

  static const Color _soil = Color(0xFF8D6E63);

  bool get _isDead => status == PlantStatus.dead;
  bool get _isWilting => status == PlantStatus.wilting;

  Color get _stem =>
      _isDead ? Colors.grey.shade600 : (_isWilting ? Colors.brown.shade400 : Colors.green.shade700);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double groundY = h * 0.80;

    _drawSoil(canvas, w, groundY);

    switch (stage) {
      case PlantStage.seed:
        _drawSeed(canvas, w, groundY);
        break;
      case PlantStage.sprout:
        _drawStem(canvas, w, groundY, h * 0.42);
        _drawLeaves(canvas, w, groundY, h * 0.42, big: false);
        break;
      case PlantStage.adult:
        _drawStem(canvas, w, groundY, h * 0.58);
        _drawLeaves(canvas, w, groundY, h * 0.58, big: true);
        _drawFlower(canvas, w, groundY - h * 0.58);
        break;
    }
  }

  void _drawSoil(Canvas canvas, double w, double groundY) {
    final Paint paint = Paint()
      ..color = _isDead ? Colors.grey.shade400 : _soil
      ..style = PaintingStyle.fill;
    canvas.drawArc(
      Rect.fromLTWH(w * 0.20, groundY, w * 0.60, w * 0.34),
      0,
      3.14159,
      true,
      paint,
    );
  }

  void _drawSeed(Canvas canvas, double w, double groundY) {
    final Paint paint = Paint()
      ..color = _isDead ? Colors.grey.shade500 : const Color(0xFFC9A227)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * 0.5, groundY - w * 0.06),
          width: w * 0.16,
          height: w * 0.11),
      paint,
    );
  }

  void _drawStem(Canvas canvas, double w, double groundY, double height) {
    final Paint paint = Paint()
      ..color = _stem
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    // 枯萎时茎向右弯，视觉上「蔫了」。
    final double bend = _isWilting ? w * 0.10 : (_isDead ? -w * 0.06 : 0);
    final Offset top = Offset(w * 0.5 + bend, groundY - height);
    canvas.drawLine(Offset(w * 0.5, groundY), top, paint);
  }

  void _drawLeaves(
    Canvas canvas,
    double w,
    double groundY,
    double height, {
    required bool big,
  }) {
    final Paint paint = Paint()
      ..color = _stem.withOpacity(0.85)
      ..style = PaintingStyle.fill;
    final double leafW = big ? w * 0.26 : w * 0.19;
    final double leafH = big ? w * 0.13 : w * 0.09;
    final double midY = groundY - height * 0.55;
    // 左叶
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * 0.5 - leafW * 0.5, midY),
          width: leafW,
          height: leafH),
      paint,
    );
    // 右叶
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * 0.5 + leafW * 0.5, midY + leafH * 0.35),
          width: leafW,
          height: leafH),
      paint,
    );
  }

  void _drawFlower(Canvas canvas, double w, double centerY) {
    final bool dead = _isDead || _isWilting;
    final Color petal = dead ? Colors.grey.shade500 : const Color(0xFFF6C445);
    final Color core = dead ? Colors.grey.shade700 : const Color(0xFF6D4C41);
    final double cx = w * 0.5;
    final double cy = centerY + w * 0.02;
    final double r = w * 0.17;

    // 花瓣（8 片，绕中心）
    final Paint petalPaint = Paint()
      ..color = petal
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 8; i++) {
      final double angle = i * 3.14159 / 4;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + r * 0.95 * _cos(angle), cy + r * 0.95 * _sin(angle)),
          width: r * 0.72,
          height: r * 0.46,
        ),
        petalPaint,
      );
    }
    // 花心
    canvas.drawCircle(Offset(cx, cy), r * 0.62, Paint()..color = core);
  }

  // 轻量三角函数（避免引入 dart:math 仅为两次调用）。
  static double _cos(double a) => _taylorCos(a);
  static double _sin(double a) => _taylorCos(a - 1.5707963267948966);

  static double _taylorCos(double x) {
    double v = x % 6.283185307179586;
    if (v > 3.141592653589793) v -= 6.283185307179586;
    if (v < -3.141592653589793) v += 6.283185307179586;
    final double x2 = v * v;
    return 1 - x2 / 2 + x2 * x2 / 24 - x2 * x2 * x2 / 720;
  }

  @override
  bool shouldRepaint(covariant _PlantPlaceholderPainter old) =>
      old.speciesId != speciesId || old.stage != stage || old.status != status;
}
