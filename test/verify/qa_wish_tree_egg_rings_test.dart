/// 玄参 2026-11-30 第六轮 · 许愿树蛋**椭圆环圈层布局**（三行横排 → 环树）。
///
/// ## 拍板与改版（玄参 2026-11-30 原话口径）
/// 「内圈的蛋小一些、放在靠上的位置；外面的蛋大一些、放在靠下的位置；
/// 圈层交错开」⇒ 旧三行横排（蛋铺到树下水面、与树脱节）改为**围着许愿树
/// 的椭圆圈层**：以树干（dx≈0.5）为中心的三圈**前半椭圆弧**——蛋只出现在
/// 观众可见的左→前→右弧段，树后方被树冠挡住不放蛋；半径逐圈增大：
///  · 外圈 4 颗：scale 0.95，dy 0.72~0.77（树底草地；iPhone 390×844 外圈蛋
///    实宽 48.2pt ≥ 48pt 热区底线）；
///  · 中圈 3 颗：scale 0.74，dy 0.66~0.69（树腰中带）；
///  · 内圈 3 颗：scale 0.55，dy 0.61~0.63（树冠下缘）。
/// 满树口径 = `kWishSlotMaxPremium = 10`（同批拍板 5/10，树上场景同一套布局，
/// 10 是最坏情况，故直接钉 10）。
///
/// ## 本测试钉下的新事实基线
///  · ① **放得开**：10 颗蛋全部落在场景内（含 1pt 容差），4 类屏幕
///    （iPhone 390×844 / iPad 834×1114 / iPad 横 1194×700 / 窄屏 360×700）；
///  · ② **同圈零重叠**：任意屏幕下同圈相邻中心距 ≥ 本圈蛋宽（自适应半轴
///    aMin/aMax 收敛证明见 `WishTreeScene.eggRings` 注释，此处实测钉住）；
///  · ③ **圈层互不侵入（带序）**：内圈 dy 带恒高于中圈带、中圈带恒高于外圈带
///    （0.61~0.63 < 0.66~0.69 < 0.72~0.77）；
///  · ④ **方位角交错**：相邻圈（外↔中、中↔内）真实共存组合最小方位角差
///    ≥ 15°，不前后正对；
///  · ⑤ **少蛋先填外圈大蛋**：1 颗 = 外圈正中大蛋；1/3/5/8/10 颗分布逐档断言；
///  · ⑥ **外圈零遮挡**：外圈蛋（最常点的）热区不被任何蛋盖住（0%）；
///    中/内圈被近圈遮蔽属舞台透视，面积上限 40% 由断言钉住（iPad 最坏
///    实测 ~27%）。
///
/// ⚠️ 覆盖率按 **Positioned 矩形**计算：蛋图 `BoxFit.contain` 有透明边距，
/// 视觉遮挡略小于矩形口径；此处钉的是布局事实，不是像素事实。
/// ⚠️ 「被后画蛋覆盖」口径：绘制顺序 = 内圈 → 中圈 → 外圈（圈层深度序），
/// 内/中圈被更近一圈的蛋部分盖住属**透视合理**（舞台前后关系），不算缺陷。
library qa_wish_tree_egg_rings_test;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sunflower_time/core/constants/prd_params.dart';
import 'package:sunflower_time/presentation/child/widgets/wish_tree_scene.dart';

/// 场景固定尺寸（iPhone 390 逻辑宽 × 844，与真机全屏 Expanded 空间同量级）。
const Size _kScene = Size(390, 844);

/// iPad 13″ 竖屏场景（AppBar 下的 Expanded 空间估算值）。
const Size _kIpadScene = Size(834, 1114);

/// iPad 横屏场景（树框只占场景宽 32%，蛋相对最大——场景边界最坏情况）。
const Size _kIpadLandscape = Size(1194, 700);

/// 窄屏（360×700）。
const Size _kNarrow = Size(360, 700);

/// 四类屏幕（圈层几何自查矩阵）。
const List<Size> _kScenes = <Size>[
  _kScene,
  _kIpadScene,
  _kIpadLandscape,
  _kNarrow,
];

/// 满级 premium 天花板（prd_params.dart `kWishSlotMaxPremium`，拍板 5/10）。
const int _kMaxEggs = 10;

/// 三圈缩放（与 `WishTreeScene.outerEggScale / midEggScale / innerEggScale` 一致）。
const List<double> _kRingScales = <double>[0.95, 0.74, 0.55];

/// 三圈容量（外 4 / 中 3 / 内 3）。
const List<int> _kRingCounts = <int>[4, 3, 3];

Widget _host({Size scene = _kScene, int eggCount = _kMaxEggs}) => MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: scene.width,
            height: scene.height,
            child: WishTreeScene(
              eggs: <WishEgg>[
                for (int i = 0; i < eggCount; i++)
                  WishEgg(
                    asset: WishTreeArt.eggWish,
                    label: 'wish egg $i',
                    onTap: () {},
                    key: Key('wish_card_$i'),
                  ),
              ],
              onStartWish: () {},
              onOpenBox: () {},
              onOpenPool: () {},
              boxLabel: 'box',
              poolLabel: 'pool',
              startLabel: 'start',
            ),
          ),
        ),
      ),
    );

/// 与 `WishTreeScene.build` 同源的树框/蛋/安全钳几何推导（防两处口径漂移）。
class _Geo {
  const _Geo({
    required this.eggSize,
    required this.treeWidth,
    required this.treeHeight,
    required this.treeLeft,
    required this.treeTop,
    required this.maxBottomDy,
  });

  final double eggSize;
  final double treeWidth;
  final double treeHeight;
  final double treeLeft;
  final double treeTop;
  final double maxBottomDy;
}

_Geo _geometryOf(Size scene) {
  final double treeHeightByHeight =
      scene.height * WishTreeSceneLayout.treeHeightRatio;
  final double treeHeightByWidth = scene.width *
          WishTreeSceneLayout.treeMaxWidthRatio /
      WishTreeSceneLayout.treeWidthHeightRatio;
  final double treeHeight = math.min(treeHeightByHeight, treeHeightByWidth);
  final double treeWidth = treeHeight * WishTreeSceneLayout.treeWidthHeightRatio;
  final double treeLeft = (scene.width - treeWidth) / 2;
  final double islandY = WishTreeSceneLayout.sceneYOfBackgroundFraction(
    scene,
    WishTreeSceneLayout.islandImageFraction,
  );
  final double treeTop =
      islandY - WishTreeSceneLayout.treeRootFraction * treeHeight;
  final double eggSize = scene.width * WishTreeSceneLayout.eggSizeRatio;
  final double actionSize =
      (scene.width * WishTreeSceneLayout.actionButtonWidthRatio).clamp(
    WishTreeSceneLayout.actionButtonMin,
    WishTreeSceneLayout.actionButtonMax,
  );
  final double maxBottomDy = WishTreeScene.eggActionSafeMaxBottomDy(
    sceneHeight: scene.height,
    actionSize: actionSize,
    treeTop: treeTop,
    treeHeight: treeHeight,
  );
  return _Geo(
    eggSize: eggSize,
    treeWidth: treeWidth,
    treeHeight: treeHeight,
    treeLeft: treeLeft,
    treeTop: treeTop,
    maxBottomDy: maxBottomDy,
  );
}

/// 槽位 → 场景矩形（与 `_EggSlot` 的 Positioned 同一换算）。
Rect _rectOf(EggDepthSlot slot, _Geo geo) {
  final double w = geo.eggSize * slot.scale;
  final double cx = geo.treeLeft + slot.dx * geo.treeWidth;
  final double cy = geo.treeTop + slot.dy * geo.treeHeight;
  return Rect.fromCenter(center: Offset(cx, cy), width: w, height: w);
}

/// 槽位在圈层表里的深度（外 4 / 中 3 / 内 3）。
int _depthOf(int index) => index < 4 ? 0 : (index < 7 ? 1 : 2);

/// [target] 被 [occluders] 的**并集**覆盖的面积占比（网格采样 40×40，轴对齐
/// 矩形下精度足够；比「逐个求和」准确——后者会把同一片区域重复计数）。
double _coveredFraction(Rect target, List<Rect> occluders) {
  const int n = 40;
  final double dw = target.width / n;
  final double dh = target.height / n;
  if (dw <= 0 || dh <= 0) return 0;
  int hits = 0;
  for (int ix = 0; ix < n; ix++) {
    for (int iy = 0; iy < n; iy++) {
      final Offset p = Offset(
        target.left + (ix + 0.5) * dw,
        target.top + (iy + 0.5) * dh,
      );
      for (final Rect o in occluders) {
        if (o.contains(p)) {
          hits++;
          break;
        }
      }
    }
  }
  return hits / (n * n);
}

List<EggDepthSlot> _slotsFor(Size scene) {
  final _Geo geo = _geometryOf(scene);
  return WishTreeScene.eggSlotsFor(
    _kMaxEggs,
    eggSize: geo.eggSize,
    sceneWidth: scene.width,
    treeWidth: geo.treeWidth,
    treeHeight: geo.treeHeight,
    maxBottomDy: geo.maxBottomDy,
  );
}

void main() {
  group('eggSlotsFor 纯函数 · 圈层表与外圈优先填充', () {
    test('圈层容量表 = 10（外 4 / 中 3 / 内 3 = kWishSlotMaxPremium）', () {
      expect(
        WishTreeScene.eggRings
            .fold<int>(0, (int s, EggRingSpec r) => s + r.capacity),
        kWishSlotMaxPremium,
      );
      expect(
        <int>[
          for (final EggRingSpec ring in WishTreeScene.eggRings) ring.capacity,
        ],
        _kRingCounts,
      );
      final List<EggDepthSlot> slots = _slotsFor(_kScene);
      expect(slots, hasLength(_kMaxEggs));
    });

    test('三圈缩放与 dy 带严格分层（圈层互不侵入的带序铁律）', () {
      for (int d = 0; d < 3; d++) {
        expect(WishTreeScene.eggRings[d].scale, _kRingScales[d],
            reason: '圈 $d 缩放');
      }
      // 内圈带（0.61~0.63）< 中圈带（0.66~0.69）< 外圈带（0.72~0.77）。
      expect(WishTreeScene.eggRings[2].dyFront,
          lessThan(WishTreeScene.eggRings[1].dySide),
          reason: '内圈最高 dy 必须低于中圈最低 dy');
      expect(WishTreeScene.eggRings[1].dyFront,
          lessThan(WishTreeScene.eggRings[0].dySide),
          reason: '中圈最高 dy 必须低于外圈最低 dy');
      // 弧上 y：侧端贴 dySide（远高）、正前落到 dyFront（近低）。
      for (final EggRingSpec ring in WishTreeScene.eggRings) {
        expect(ring.dyFront, greaterThan(ring.dySide), reason: '近低远高');
      }
    });

    test('少蛋档位（1/3/5/8/10）：先挂的蛋全在外圈大蛋位，1 颗 = 外圈正中', () {
      // 1 颗：外圈正中（θ=90° → dx 居中、dy = dyFront）。
      final List<EggDepthSlot> one = WishTreeScene.eggSlotsFor(
        1,
        eggSize: 50.7,
        sceneWidth: 390,
        treeWidth: 455.8,
        treeHeight: 607.7,
      );
      expect(one[0].depth, 0);
      expect(one[0].dx, closeTo(0.5, 1e-9), reason: '外圈正中');
      expect(one[0].dy, closeTo(WishTreeScene.eggRings[0].dyFront, 1e-9));
      expect(one[0].scale, WishTreeScene.outerEggScale);
      // ≤4 颗全部在外圈（depth 0）。
      for (final int n in <int>[1, 3, 4]) {
        final List<EggDepthSlot> slots = WishTreeScene.eggSlotsFor(
          n,
          eggSize: 50.7,
          sceneWidth: 390,
          treeWidth: 455.8,
          treeHeight: 607.7,
        );
        expect(slots, hasLength(n));
        for (int i = 0; i < n; i++) {
          expect(slots[i].depth, 0,
              reason: 'n=$n：第 $i 颗（treeSlot 第 $i 名）必须在外圈');
        }
      }
      // 5 颗：外 4 + 中 1；8 颗：外 4 + 中 3 + 内 1（外圈优先逐圈填满）。
      for (final int n in <int>[5, 8]) {
        final List<EggDepthSlot> slots = WishTreeScene.eggSlotsFor(
          n,
          eggSize: 50.7,
          sceneWidth: 390,
          treeWidth: 455.8,
          treeHeight: 607.7,
        );
        for (int i = 0; i < n; i++) {
          expect(slots[i].depth, _depthOf(i),
              reason: 'n=$n：第 $i 颗深度（treeSlot 升序逐位对应槽位表）');
        }
      }
      // 满树 10：外 4 / 中 3 / 内 3，缩放三档递减。
      final List<EggDepthSlot> ten = WishTreeScene.eggSlotsFor(
        10,
        eggSize: 50.7,
        sceneWidth: 390,
        treeWidth: 455.8,
        treeHeight: 607.7,
      );
      int idx = 0;
      for (int d = 0; d < 3; d++) {
        for (int k = 0; k < _kRingCounts[d]; k++) {
          expect(ten[idx].depth, d, reason: 'egg#$idx 圈层');
          expect(ten[idx].scale, _kRingScales[d], reason: 'egg#$idx 缩放');
          idx++;
        }
      }
    });

    test('相邻圈方位角交错 ≥ 15°（真实共存组合全覆盖，不前后正对）', () {
      // 外圈优先填满 ⇒ 中/内圈出现时外圈必为满圈 k=4；中圈出现时中圈必满 k=3
      // 才轮到内圈（逐圈填满铁律）。故只需断言：外圈满圈 × 中圈各 k、
      // 中圈满圈 × 内圈各 k。
      final List<double> outerFull =
          WishTreeScene.eggRings[0].angleSetsByCount[3];
      final EggRingSpec mid = WishTreeScene.eggRings[1];
      final EggRingSpec inner = WishTreeScene.eggRings[2];
      for (final List<double> midSet in mid.angleSetsByCount) {
        for (final double a in outerFull) {
          for (final double b in midSet) {
            expect((a - b).abs(), greaterThanOrEqualTo(15.0),
                reason: '外↔中 方位角 $a/$b 不得前后正对');
          }
        }
      }
      for (final List<double> innerSet in inner.angleSetsByCount) {
        for (final double a in mid.angleSetsByCount[2]) {
          for (final double b in innerSet) {
            expect((a - b).abs(), greaterThanOrEqualTo(15.0),
                reason: '中↔内 方位角 $a/$b 不得前后正对');
          }
        }
      }
    });

    test('四类屏幕 ×10 蛋：全部在场景内（含 1pt 容差）', () {
      for (final Size scene in _kScenes) {
        final _Geo geo = _geometryOf(scene);
        final List<EggDepthSlot> slots = _slotsFor(scene);
        expect(slots, hasLength(_kMaxEggs), reason: 'scene=$scene');
        for (int i = 0; i < slots.length; i++) {
          final Rect r = _rectOf(slots[i], geo);
          expect(r.left, greaterThanOrEqualTo(-1.0),
              reason: 'scene=$scene 蛋 $i 左缘不得越出场景');
          expect(r.top, greaterThanOrEqualTo(-1.0),
              reason: 'scene=$scene 蛋 $i 顶缘不得越出场景');
          expect(r.right, lessThanOrEqualTo(scene.width + 1.0),
              reason: 'scene=$scene 蛋 $i 右缘不得越出场景');
          expect(r.bottom, lessThanOrEqualTo(scene.height + 1.0),
              reason: 'scene=$scene 蛋 $i 底缘不得越出场景');
        }
      }
    });

    test('四类屏幕：同圈相邻中心距 ≥ 本圈蛋宽（同圈零重叠）', () {
      for (final Size scene in _kScenes) {
        final _Geo geo = _geometryOf(scene);
        final List<EggDepthSlot> slots = _slotsFor(scene);
        int idx = 0;
        for (int d = 0; d < 3; d++) {
          for (int k = 1; k < _kRingCounts[d]; k++) {
            final Offset a = Offset(
              slots[idx + k - 1].dx,
              slots[idx + k - 1].dy,
            );
            final Offset b = Offset(slots[idx + k].dx, slots[idx + k].dy);
            // 归一化坐标换算成场景像素距（dx×树框宽、dy×树框高）。
            final double dist = math.sqrt(
              math.pow((b.dx - a.dx) * geo.treeWidth, 2) +
                  math.pow((b.dy - a.dy) * geo.treeHeight, 2),
            );
            expect(dist, greaterThanOrEqualTo(geo.eggSize * _kRingScales[d]),
                reason: 'scene=$scene 圈 $d 第 $k 对相邻蛋：同圈零重叠');
          }
          idx += _kRingCounts[d];
        }
      }
    });

    test(
        'iPad 横屏 1194×700（安全钳真实触发）：统一偏移钳制——带序不倒挂、'
        '10 蛋全在场景内、同圈零重叠', () {
      final _Geo geo = _geometryOf(_kIpadLandscape);
      // 场景前提自证：该视口 maxBottomDy 真低于未钳蛋底缘 ⇒ 底部安全钳
      // 真实生效（否则下面带序断言对钳制行为没有约束力）。
      final List<EggDepthSlot> raw = WishTreeScene.eggSlotsFor(
        _kMaxEggs,
        eggSize: geo.eggSize,
        sceneWidth: _kIpadLandscape.width,
        treeWidth: geo.treeWidth,
        treeHeight: geo.treeHeight,
      );
      double rawWorst = double.negativeInfinity;
      for (final EggDepthSlot s in raw) {
        rawWorst = math.max(
          rawWorst,
          s.dy + geo.eggSize * s.scale / 2 / geo.treeHeight,
        );
      }
      expect(rawWorst, greaterThan(geo.maxBottomDy),
          reason: '1194×700 必须真实触发底部安全钳（maxBottomDy='
              '${geo.maxBottomDy.toStringAsFixed(3)} < 未钳最坏底缘 '
              '${rawWorst.toStringAsFixed(3)}）');

      final List<EggDepthSlot> slots = _slotsFor(_kIpadLandscape);
      expect(slots, hasLength(_kMaxEggs));

      // ── ① 带序不倒挂（QA 复验返工口径）：外圈最低 dy > 中圈最高 dy、
      //    中圈最低 dy > 内圈最高 dy——允许带间靠近，但不反转、不侵入。
      double minOuterDy = double.infinity, maxOuterDy = 0;
      double minMidDy = double.infinity, maxMidDy = 0;
      double minInnerDy = double.infinity, maxInnerDy = 0;
      for (int i = 0; i < slots.length; i++) {
        final double dy = slots[i].dy;
        if (_depthOf(i) == 0) {
          minOuterDy = math.min(minOuterDy, dy);
          maxOuterDy = math.max(maxOuterDy, dy);
        } else if (_depthOf(i) == 1) {
          minMidDy = math.min(minMidDy, dy);
          maxMidDy = math.max(maxMidDy, dy);
        } else {
          minInnerDy = math.min(minInnerDy, dy);
          maxInnerDy = math.max(maxInnerDy, dy);
        }
      }
      // ignore: avoid_print
      print('[QA-eggRings-1194x700] maxBottomDy='
          '${geo.maxBottomDy.toStringAsFixed(4)} 统一平移后三带实测：'
          '外 ${minOuterDy.toStringAsFixed(4)}~${maxOuterDy.toStringAsFixed(4)} / '
          '中 ${minMidDy.toStringAsFixed(4)}~${maxMidDy.toStringAsFixed(4)} / '
          '内 ${minInnerDy.toStringAsFixed(4)}~${maxInnerDy.toStringAsFixed(4)}');
      expect(minOuterDy, greaterThan(maxMidDy),
          reason: '带序不得倒挂：外圈（最低蛋 dy=${minOuterDy.toStringAsFixed(4)}）'
              '必须仍低于中圈（最高蛋 dy=${maxMidDy.toStringAsFixed(4)}）——'
              '统一偏移钳制保带序，逐蛋钳会反转此断言');
      expect(minMidDy, greaterThan(maxInnerDy),
          reason: '带序不得倒挂：中圈（最低蛋 dy=${minMidDy.toStringAsFixed(4)}）'
              '必须仍低于内圈（最高蛋 dy=${maxInnerDy.toStringAsFixed(4)}）');

      // ── ② 10 蛋全部在场景内（含 1pt 容差）且底缘不越入按钮区。
      for (int i = 0; i < slots.length; i++) {
        final Rect r = _rectOf(slots[i], geo);
        expect(r.left, greaterThanOrEqualTo(-1.0),
            reason: '蛋 $i 左缘不得越出场景（横向树框外属既有行为，'
                '但场景内必须保住）');
        expect(r.top, greaterThanOrEqualTo(-1.0), reason: '蛋 $i 顶缘');
        expect(r.right, lessThanOrEqualTo(_kIpadLandscape.width + 1.0),
            reason: '蛋 $i 右缘不得越出场景');
        expect(r.bottom, lessThanOrEqualTo(_kIpadLandscape.height + 1.0),
            reason: '蛋 $i 底缘不得越出场景');
        final double halfHeight = geo.eggSize * slots[i].scale / 2 / geo.treeHeight;
        final bool safe = slots[i].dy + halfHeight <= geo.maxBottomDy + 1e-9;
        final bool floored = slots[i].dy == 0.2;
        expect(safe || floored, isTrue,
            reason: '蛋 $i 底缘必须被钳到按钮区之上（或触及防御下限 0.2）');
      }

      // ── ③ 同圈零重叠（统一平移不改变圈内相对几何，仍钉住）。
      int idx = 0;
      for (int d = 0; d < 3; d++) {
        for (int k = 1; k < _kRingCounts[d]; k++) {
          final double dist = math.sqrt(
            math.pow((slots[idx + k].dx - slots[idx + k - 1].dx) * geo.treeWidth, 2) +
                math.pow((slots[idx + k].dy - slots[idx + k - 1].dy) * geo.treeHeight, 2),
          );
          expect(dist, greaterThanOrEqualTo(geo.eggSize * _kRingScales[d]),
              reason: '圈 $d 第 $k 对相邻蛋：同圈零重叠');
        }
        idx += _kRingCounts[d];
      }
    });

    test('iPhone 390×844：外圈蛋实宽 ≥ 48pt 热区底线', () {
      final _Geo geo = _geometryOf(_kScene);
      final double outerWidth = geo.eggSize * WishTreeScene.outerEggScale;
      expect(outerWidth, greaterThanOrEqualTo(48.0),
          reason: '外圈蛋热区底线（玄参装机实测口径）');
    });

    test('maxBottomDy 安全钳：蛋底缘不越入按钮区（防御下限 0.2 保留）', () {
      final List<EggDepthSlot> slots = WishTreeScene.eggSlotsFor(
        _kMaxEggs,
        eggSize: 50.7,
        sceneWidth: 390,
        treeWidth: 455.8,
        treeHeight: 607.7,
        maxBottomDy: 0.5,
      );
      for (final EggDepthSlot slot in slots) {
        final double halfHeight = 50.7 * slot.scale / 2 / 607.7;
        final bool clamped = slot.dy + halfHeight <= 0.5 + 1e-9;
        final bool floored = slot.dy == 0.2;
        expect(clamped || floored, isTrue,
            reason: '蛋底缘必须被钳到 0.5 之上，或触及防御下限 0.2');
      }
    });

    test('>10 防御分支：循环复用槽位表，前 10 槽逐位不变', () {
      final List<EggDepthSlot> ten = WishTreeScene.eggSlotsFor(
        _kMaxEggs,
        eggSize: 50.7,
        sceneWidth: 390,
        treeWidth: 455.8,
        treeHeight: 607.7,
      );
      final List<EggDepthSlot> twelve = WishTreeScene.eggSlotsFor(
        12,
        eggSize: 50.7,
        sceneWidth: 390,
        treeWidth: 455.8,
        treeHeight: 607.7,
      );
      expect(twelve, hasLength(12));
      for (int i = 0; i < _kMaxEggs; i++) {
        expect(twelve[i].dx, ten[i].dx, reason: '前 10 槽不因防御分支漂移');
        expect(twelve[i].dy, ten[i].dy);
        expect(twelve[i].scale, ten[i].scale);
      }
      // 循环复用：第 11/12 颗回到第 1/2 槽。
      expect(twelve[10].dx, ten[0].dx);
      expect(twelve[11].dx, ten[1].dx);
    });
  });

  testWidgets('玄参满树 10 蛋：椭圆环圈层铺开（iPhone 390×844）',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host());
    // 循环树是无限动画（AnimationController.repeat）→ 禁 pumpAndSettle，
    // 有界推进即可（蛋是静态 Positioned，首帧即定位完毕）。
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    // ── ① 10 颗蛋全部在场、无布局异常、不越出场景 ──────────────────────
    expect(tester.takeException(), isNull,
        reason: '满树 10 蛋不得产生任何布局异常 / 溢出');
    for (int i = 0; i < _kMaxEggs; i++) {
      expect(find.byKey(Key('wish_card_$i')), findsOneWidget,
          reason: '第 $i 颗蛋必须在场景中渲染');
    }

    final List<Rect> rects = <Rect>[
      for (int i = 0; i < _kMaxEggs; i++)
        tester.getRect(find.byKey(Key('wish_card_$i'))),
    ];
    for (int i = 0; i < _kMaxEggs; i++) {
      final Rect r = rects[i];
      expect(r.left, greaterThanOrEqualTo(-1.0),
          reason: '蛋 $i 左缘不得越出场景');
      expect(r.top, greaterThanOrEqualTo(-1.0), reason: '蛋 $i 顶缘不得越出场景');
      expect(r.right, lessThanOrEqualTo(_kScene.width + 1.0),
          reason: '蛋 $i 右缘不得越出场景');
      expect(r.bottom, lessThanOrEqualTo(_kScene.height + 1.0),
          reason: '蛋 $i 底缘不得越出场景');
    }

    // ── ② 10 个不同中心（禁止同心 / 近同心）────────────────────────────
    const double centerEps = 0.5;
    final List<Offset> centers = <Offset>[];
    for (final Rect r in rects) {
      final Offset c = r.center;
      final bool isNew = centers.every((Offset o) =>
          (o.dx - c.dx).abs() > centerEps || (o.dy - c.dy).abs() > centerEps);
      expect(isNew, isTrue,
          reason: '蛋中心 $c 与已有中心重复——圈层布局要求 10 个不同中心');
      centers.add(c);
    }
    expect(centers, hasLength(_kMaxEggs));

    // ── ③ 三圈缩放（外 0.95 / 中 0.74 / 内 0.55，梯度明显）──────────────
    int idx = 0;
    for (int d = 0; d < 3; d++) {
      for (int k = 0; k < _kRingCounts[d]; k++) {
        expect(rects[idx].width,
            closeTo(_kScene.width * WishTreeSceneLayout.eggSizeRatio * _kRingScales[d], 1.0),
            reason: 'egg#$idx 应为圈层 $d（scale ${_kRingScales[d]}）');
        idx++;
      }
    }
    // 内高外低的舞台关系：外圈行整体低于内圈行（玄参「内圈靠上、外圈靠下」）。
    final double outerCenterY =
        rects.sublist(0, 4).fold<double>(0, (double s, Rect r) => s + r.center.dy) / 4;
    final double innerCenterY =
        rects.sublist(7).fold<double>(0, (double s, Rect r) => s + r.center.dy) / 3;
    expect(outerCenterY, greaterThan(innerCenterY),
        reason: '外圈必须比内圈低（内高外低的环树透视）');
    // 外圈实宽 ≥ 48pt 热区底线。
    expect(rects[0].width, greaterThanOrEqualTo(48.0));

    // ── ④ 外圈零遮挡 + 中/内圈遮蔽上限 40% ──────────────────────────────
    // 绘制顺序 = 内 → 中 → 外；「被后画蛋覆盖」的外圈蛋必须是 0。
    final List<String> lines = <String>[];
    for (int i = 0; i < _kMaxEggs; i++) {
      final int myDepth = _depthOf(i);
      final List<Rect> nearer = <Rect>[
        for (int j = 0; j < _kMaxEggs; j++)
          if (j != i && _depthOf(j) < myDepth) rects[j],
      ];
      final double ratio = _coveredFraction(rects[i], nearer);
      lines.add('egg#$i depth$myDepth '
          'rect=${rects[i].left.toStringAsFixed(1)},'
          '${rects[i].top.toStringAsFixed(1)} '
          'w=${rects[i].width.toStringAsFixed(1)} '
          'coveredByNearer=${(ratio * 100).toStringAsFixed(1)}%');
      if (myDepth == 0) {
        expect(ratio, 0.0,
            reason: '外圈蛋 #$i 热区必须完整（被更近的蛋盖住 $ratio）——'
                '外圈是孩子最常点的蛋');
      } else {
        expect(ratio, lessThan(0.40),
            reason: '蛋 #$i（圈层 $myDepth）被近圈遮蔽 $ratio 超上限——布局退化');
      }
    }
    // ignore: avoid_print
    print('[QA-eggRings] 场景=$_kScene');
    for (final String l in lines) {
      // ignore: avoid_print
      print('[QA-eggRings] $l');
    }
  });

  testWidgets('z 序钉死：绘制顺序 = 圈层序（内 3 → 中 3 → 外 4，圈内稳定）',
      (WidgetTester tester) async {
    // 遮挡断言按索引几何推「谁盖谁」，不读真实绘制顺序——变异（回退
    // eggPaintOrder 排序）会是假绿。本断言直接读 Stack 子节点顺序（= 绘制
    // 顺序）：蛋的 Positioned 以 Semantics 为 child，可精确捞出并按序断言。
    await tester.pumpWidget(_host());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    final double eggSize = _kScene.width * WishTreeSceneLayout.eggSizeRatio;
    final List<double> paintWidths = tester
        .widgetList<Positioned>(find.byWidgetPredicate(
      (Widget w) => w is Positioned && w.child is Semantics,
    ))
        .map((Positioned p) => p.width!)
        .toList();
    expect(paintWidths, hasLength(_kMaxEggs),
        reason: '10 颗蛋的 Positioned 都必须在场景 Stack 里');

    // 圈层序：内（scale 0.55，最先画）→ 中（0.74）→ 外（0.95，最后画）。
    final List<double> expected = <double>[
      for (int d = 2; d >= 0; d--)
        for (int k = 0; k < _kRingCounts[d]; k++) eggSize * _kRingScales[d],
    ];
    for (int i = 0; i < _kMaxEggs; i++) {
      expect(paintWidths[i], closeTo(expected[i], 1e-6),
          reason: '绘制序 #$i 应为圈层档 ${expected[i] / eggSize}（实际 '
              '${paintWidths[i] / eggSize}）——z 序必须内先画、外后画');
    }
  });

  testWidgets('少蛋档位 widget 直证：1 颗 = 外圈正中大蛋',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(eggCount: 1));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    final Rect r = tester.getRect(find.byKey(const Key('wish_card_0')));
    final double eggSize = _kScene.width * WishTreeSceneLayout.eggSizeRatio;
    expect(r.width, closeTo(eggSize * WishTreeScene.outerEggScale, 1.0),
        reason: '单颗蛋必须是外圈大蛋（0.95）');
    expect(r.center.dx, closeTo(_kScene.width / 2, 1.0),
        reason: '单颗蛋 = 外圈正中（θ=90°）');
  });

  testWidgets('iPad 13″ 场景（834×1114）：10 蛋同样放得开、外圈零遮挡',
      (WidgetTester tester) async {
    tester.view.physicalSize =
        Size(_kIpadScene.width * 2, _kIpadScene.height * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(scene: _kIpadScene));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    final List<Rect> rects = <Rect>[
      for (int i = 0; i < _kMaxEggs; i++)
        tester.getRect(find.byKey(Key('wish_card_$i'))),
    ];
    for (int i = 0; i < _kMaxEggs; i++) {
      final Rect r = rects[i];
      expect(r.left, greaterThanOrEqualTo(-1.0), reason: '蛋 $i 左缘');
      expect(r.top, greaterThanOrEqualTo(-1.0), reason: '蛋 $i 顶缘');
      expect(r.right, lessThanOrEqualTo(_kIpadScene.width + 1.0), reason: '蛋 $i 右缘');
      expect(r.bottom, lessThanOrEqualTo(_kIpadScene.height + 1.0), reason: '蛋 $i 底缘');
    }
    // 外圈 4 颗零遮挡。
    for (int i = 0; i < 4; i++) {
      final List<Rect> nearer = <Rect>[
        for (int j = 0; j < _kMaxEggs; j++)
          if (j != i && _depthOf(j) < _depthOf(i)) rects[j],
      ];
      expect(_coveredFraction(rects[i], nearer), 0.0,
          reason: 'iPad 外圈蛋 #$i 不得被任何蛋盖住');
    }
    // 中/内圈遮蔽上限 40%。
    for (int i = 4; i < _kMaxEggs; i++) {
      final List<Rect> nearer = <Rect>[
        for (int j = 0; j < _kMaxEggs; j++)
          if (j != i && _depthOf(j) < _depthOf(i)) rects[j],
      ];
      expect(_coveredFraction(rects[i], nearer), lessThan(0.40),
          reason: 'iPad 蛋 #$i 被近圈遮蔽超上限——布局退化');
    }
    // 三圈缩放在 iPad 上同样成立。
    expect(rects[0].width,
        closeTo(_kIpadScene.width * WishTreeSceneLayout.eggSizeRatio * 0.95, 1.0));
    expect(rects[9].width,
        closeTo(_kIpadScene.width * WishTreeSceneLayout.eggSizeRatio * 0.55, 1.0));
  });

  testWidgets(
      'iPad 横屏 1194×700（widget 直证）：统一偏移钳制——带序不倒挂、'
      '10 蛋全在场景内、底缘不越入按钮区', (WidgetTester tester) async {
    tester.view.physicalSize =
        Size(_kIpadLandscape.width * 2, _kIpadLandscape.height * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(scene: _kIpadLandscape));
    // 无限动画 → 有界推进（蛋是静态 Positioned，首帧即定位完毕）。
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull,
        reason: '横屏 10 蛋统一偏移钳制不得产生任何布局异常');
    final List<Rect> rects = <Rect>[
      for (int i = 0; i < _kMaxEggs; i++)
        tester.getRect(find.byKey(Key('wish_card_$i'))),
    ];

    // ① 带序不倒挂（矩形中心 dy）：外圈最低中心 > 中圈最高中心、
    //    中圈最低中心 > 内圈最高中心。逐蛋钳变异（回退旧算法）会反转此断言。
    double minOuterC = double.infinity, maxMidC = 0;
    double minMidC = double.infinity, maxInnerC = 0;
    for (int i = 0; i < _kMaxEggs; i++) {
      final double cy = rects[i].center.dy;
      if (_depthOf(i) == 0) {
        minOuterC = math.min(minOuterC, cy);
      } else if (_depthOf(i) == 1) {
        maxMidC = math.max(maxMidC, cy);
        minMidC = math.min(minMidC, cy);
      } else {
        maxInnerC = math.max(maxInnerC, cy);
      }
    }
    expect(minOuterC, greaterThan(maxMidC),
        reason: '横屏带序不得倒挂：外圈最低中心（${minOuterC.toStringAsFixed(1)}）'
            '必须低于中圈最高中心（${maxMidC.toStringAsFixed(1)}）');
    expect(minMidC, greaterThan(maxInnerC),
        reason: '横屏带序不得倒挂：中圈最低中心（${minMidC.toStringAsFixed(1)}）'
            '必须低于内圈最高中心（${maxInnerC.toStringAsFixed(1)}）');

    // ② 10 蛋全部在场景内（含 1pt 容差）。
    for (int i = 0; i < _kMaxEggs; i++) {
      final Rect r = rects[i];
      expect(r.left, greaterThanOrEqualTo(-1.0),
          reason: '蛋 $i 左缘不得越出场景（横向超出树框属既有行为，'
              '但场景内必须保住）');
      expect(r.top, greaterThanOrEqualTo(-1.0), reason: '蛋 $i 顶缘');
      expect(r.right, lessThanOrEqualTo(_kIpadLandscape.width + 1.0),
          reason: '蛋 $i 右缘不得越出场景');
      expect(r.bottom, lessThanOrEqualTo(_kIpadLandscape.height + 1.0),
          reason: '蛋 $i 底缘不得越出场景');
    }

    // ③ 底缘不越入按钮区（widget 实测 = 生产公式同源：eggActionSafeMaxBottomDy
    //    对应的场景像素线）。
    final _Geo geo = _geometryOf(_kIpadLandscape);
    final double buttonTop = geo.treeTop + geo.maxBottomDy * geo.treeHeight;
    for (int i = 0; i < _kMaxEggs; i++) {
      expect(rects[i].bottom, lessThanOrEqualTo(buttonTop + 1e-6),
          reason: '蛋 $i 底缘（${rects[i].bottom.toStringAsFixed(1)}）不得越入'
              '按钮区（buttonTop=${buttonTop.toStringAsFixed(1)}）');
    }
  });
}
