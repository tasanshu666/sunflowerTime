/// 严过关 · 2026-12-01 双端布局独立验证（木隔板展示架 + 头像弹窗缩小/右侧滑块）。
///
/// 本文件是本批两项改动的**新增受控断言**，不复用工程师既有用例：
///  · A 头像弹窗：iPhone 320×568 / iPad 1194×834 两种视口下
///     ① 卡片宽/高随机型自适应（cardWidthOf / cardHeightOf，iPad 高上限 660）；
///     ② 列数恒 3（columnsOf，iPad 与手机一致）；③ 网格在卡片内部滚动
///     （maxScrollExtent > 0 且拖动后 pixels 变化）；④ RawScrollbar 与
///     SingleChildScrollView 共用同一 ScrollController；⑤ 无 RenderFlex 溢出；
///     ⑥ 16 个 avatar_option key 齐全；⑦ 条目格 = optionWidthOf（放大 72~96）。
///  · B 展示架：两视口对应内容宽 294 / 552 下
///     ① 搁板铺满内容宽；② 搁板高 = plankHeightOf(内容宽)（48.2 / 64 封顶）；
///     ③ 蛋图 72≤size≤108；④ 搁板一行一条；⑤ 无溢出。
///  · C 反假绿：用故意失败的 AssetBundle 强逼木隔板 errorBuilder 分支，
///     断言不崩、不白屏、尺寸仍铺满。
library qa_shelf_avatar_dual_device_test;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sunflower_time/core/constants/prd_params.dart';
import 'package:sunflower_time/domain/entities/enums.dart';
import 'package:sunflower_time/domain/entities/plant_species.dart';
import 'package:sunflower_time/presentation/child/widgets/child_avatar.dart';
import 'package:sunflower_time/presentation/child/widgets/wish_shelf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // ---------- 通用工具 ----------

  /// 设定逻辑视口（devicePixelRatio=1 ⇒ physicalSize 即逻辑尺寸）。
  Future<void> setViewport(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pump();
  }

  /// 15 个物种（阳光 1 + 15 = 16 项 = 6 行，触发内部滚动）。
  List<PlantSpecies> makeSpecies(int n) => List<PlantSpecies>.generate(
        n,
        (int i) => PlantSpecies(
          id: 'species_qa_$i',
          name: 'QA植物$i',
          rarity: Rarity.common,
          baseCostHigh: 10,
          baseCostLow: 5,
          growthHoursPerStage: 1,
        ),
      );

  /// 弹出头像选择卡（裸 MaterialApp + Scaffold 即可：L10nScope 自带 delegates）。
  Future<void> openAvatarDialog(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (BuildContext context) => Center(
            child: ElevatedButton(
              key: const Key('qa_open_avatar'),
              onPressed: () => showChildAvatarPickerDialog(
                context,
                currentAvatar: kChildAvatarSun,
                plantedSpeciesIds: const <String>{},
                species: makeSpecies(15),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.byKey(const Key('qa_open_avatar')));
    await tester.pumpAndSettle();
  }

  /// 收集本次 pump 期间的所有异常，返回其中的 RenderFlex 溢出错误。
  List<String> overflowErrors(WidgetTester tester) {
    final List<String> all = <String>[];
    Object? e;
    while ((e = tester.takeException()) != null) {
      all.add(e.toString());
    }
    return all
        .where((String s) =>
            s.contains('overflowed') || s.contains('RenderFlex'))
        .toList();
  }

  Finder dialog() =>
      find.byKey(const ValueKey<String>('child_avatar_dialog'));

  // =====================================================================
  // A. 头像弹窗双端布局
  // =====================================================================
  for (final MapEntry<String, Size> vp in <MapEntry<String, Size>>[
    const MapEntry<String, Size>('iPhone 320×568', Size(320, 568)),
    const MapEntry<String, Size>('iPad 1194×834', Size(1194, 834)),
  ]) {
    testWidgets('头像弹窗 · ${vp.key}：机型自适应尺寸 / 列数恒3 / 内部滚动 / 滑块同控制器 / 无溢出',
        (WidgetTester tester) async {
      // Arrange
      await setViewport(tester, vp.value);
      final double screenH = tester.view.physicalSize.height /
          tester.view.devicePixelRatio;

      // Act
      await openAvatarDialog(tester);

      // Assert ① 卡片按机型自适应：宽 = cardWidthOf(屏宽)、高 ≤ cardHeightOf(屏高,屏宽)。
      //   iPad（屏宽 ≥600）高上限 660 = 440×1.5（玄参三轮「再加一半」）。
      expect(dialog(), findsOneWidget, reason: '弹窗卡片必须在场');
      final Size card = tester.getSize(dialog());
      final double screenW =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      final double expectedMaxH =
          AvatarPickerCardMetrics.cardHeightOf(screenH, screenW);
      final double expectedMaxW = AvatarPickerCardMetrics.cardWidthOf(screenW);
      expect(card.height, lessThanOrEqualTo(expectedMaxH + 1.0),
          reason:
              '${vp.key} 卡高 ${card.height.toStringAsFixed(1)} 必须 ≤ cardHeightOf(${screenH.toStringAsFixed(0)},${screenW.toStringAsFixed(0)})='
              '${expectedMaxH.toStringAsFixed(1)}（手机 440 / iPad 660 上限）');
      expect(card.width, closeTo(expectedMaxW, 1.0),
          reason: '${vp.key} 卡宽应 = cardWidthOf(${screenW.toStringAsFixed(0)})='
              '${expectedMaxW.toStringAsFixed(1)}（窄屏按屏宽收缩，宽屏 400 封顶）');
      // 列数恒 3（iPad 与手机一致）⇒ 首行 3 个在同一 y 上。
      // 🔴 选项顺序 = [阳光, species_qa_0, species_qa_1, ...]，首行是
      //    「阳光 + 前 N-1 个物种」，不是 species_qa_0..N-1（会跨到第二行）。
      final int expectedCols = AvatarPickerCardMetrics.columnsOf(expectedMaxW);
      final List<double> firstRowYs = <double>[
        tester
            .getCenter(find.byKey(
                const ValueKey<String>('avatar_option_$kChildAvatarSun')))
            .dy,
        for (int i = 0; i < expectedCols - 1; i++)
          tester
              .getCenter(find.byKey(
                  ValueKey<String>('avatar_option_species_qa_$i')))
              .dy,
      ];
      expect(firstRowYs.every((double y) => (y - firstRowYs.first).abs() < 1.0),
          isTrue,
          reason: '${vp.key} 首行应有 $expectedCols 个（列数恒 3，与手机一致）');

      // Assert ⑥ 条目格放大：= optionWidthOf(cardWidth)（72~96，iPad/宽屏 96）。
      for (int i = 0; i < 15; i++) {
        final double w = tester.getSize(
                find.byKey(ValueKey<String>('avatar_option_species_qa_$i')))
            .width;
        expect(w,
            closeTo(AvatarPickerCardMetrics.optionWidthOf(expectedMaxW), 1.0),
            reason:
                '${vp.key} 条目格应 = optionWidthOf(${expectedMaxW.toStringAsFixed(0)})='
                '${AvatarPickerCardMetrics.optionWidthOf(expectedMaxW).toStringAsFixed(1)}，实测 $w');
      }

      // Assert ② RawScrollbar 与 SingleChildScrollView 同 controller。
      final Finder barFinder = find.descendant(
          of: dialog(), matching: find.byType(RawScrollbar));
      final Finder svFinder = find.descendant(
          of: dialog(), matching: find.byType(SingleChildScrollView));
      expect(barFinder, findsOneWidget, reason: '右侧滑块必须存在');
      expect(svFinder, findsOneWidget, reason: '网格必须在卡片内部滚动');
      final ScrollController? barCtrl =
          tester.widget<RawScrollbar>(barFinder).controller;
      final ScrollController? svCtrl =
          tester.widget<SingleChildScrollView>(svFinder).controller;
      expect(barCtrl, isNotNull, reason: 'RawScrollbar 必须显式带 controller');
      expect(svCtrl, isNotNull, reason: 'SingleChildScrollView 必须显式带 controller');
      expect(identical(barCtrl, svCtrl), isTrue,
          reason: '滑块与滚动视图必须共用同一 ScrollController，否则滑块位置错乱');

      // Assert ③ 内容确实超出网格视口 → 内部滚动必要且有效。
      final ScrollableState scrollable = tester.state<ScrollableState>(
          find.descendant(of: dialog(), matching: find.byType(Scrollable)));
      expect(scrollable.position.maxScrollExtent, greaterThan(0.0),
          reason: '16 项 / 6 行应超出卡片网格视口，需内部滚动');
      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -160));
      await tester.pumpAndSettle();
      expect(scrollable.position.pixels, greaterThan(0.0),
          reason: '拖动后网格应真正在卡片内部滚动');

      // Assert ④ 无 RenderFlex 溢出。
      expect(overflowErrors(tester), isEmpty,
          reason: '${vp.key} 头像弹窗不得出现 RenderFlex 溢出');

      // Assert ⑤ 16 个 avatar_option key 齐全（阳光 + 15 物种）。
      for (int i = 0; i < 15; i++) {
        expect(
            find.byKey(ValueKey<String>('avatar_option_species_qa_$i')),
            findsOneWidget,
            reason: 'avatar_option_species_qa_$i 必须在场');
      }
      expect(
          find.byKey(const ValueKey<String>('avatar_option_$kChildAvatarSun')),
          findsOneWidget,
          reason: '阳光选项必须在场');
    });
  }

  // =====================================================================
  // B. 展示架双端布局（内容宽 294 / 552）
  // =====================================================================
  for (final MapEntry<String, (Size, double)> vp in
      <MapEntry<String, (Size, double)>>[
    const MapEntry<String, (Size, double)>(
        'iPhone 320×568 / 内容宽 294',
        (Size(320, 568), 294.0)),
    const MapEntry<String, (Size, double)>(
        'iPad 1194×834 / 内容宽 552',
        (Size(1194, 834), 552.0)),
  ]) {
    testWidgets('展示架 · ${vp.key}：搁板铺满 / 高度钳位 / 蛋图 72~108 / 无溢出',
        (WidgetTester tester) async {
      // Arrange：panel 左右 padding 8+8 + 描边 1+1 ⇒ 外层 SizedBox = 内容宽 + 18。
      final double contentWidth = vp.value.$2;
      await setViewport(tester, vp.value.$1);
      final List<WishShelfEgg> eggs = List<WishShelfEgg>.generate(
        9,
        (int i) => WishShelfEgg(
          id: 'qa_$i',
          asset: 'assets/wish_tree/placeholder_egg.png',
          label: '愿望$i',
          onTap: () {},
        ),
      );
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: contentWidth + 18,
              child: WishShelf(
                eggs: eggs,
                emptyText: '空',
                emptyKey: const Key('qa_shelf_empty'),
              ),
            ),
          ),
        ),
      ));
      await tester.pump();

      // Assert ① 搁板铺满内容宽，一行一条（9 蛋 / 3 列 = 3 条）。
      for (int row = 0; row < 3; row++) {
        final Finder plank = find.byKey(Key('wish_shelf_plank_$row'));
        expect(plank, findsOneWidget, reason: '第 $row 行搁板必须在场');
        final Size plankSize = tester.getSize(plank);
        expect(plankSize.width, closeTo(contentWidth, 1.0),
            reason: '搁板宽应铺满内容宽 $contentWidth，实测 ${plankSize.width.toStringAsFixed(1)}');
        // Assert ② 搁板高 = plankHeightOf(内容宽)：294→48.2，552→64 封顶。
        // 注意 getSize 含 Container 的 margin bottom 14（该 margin 本身是不变量）。
        expect(plankSize.height - 14,
            closeTo(WishShelf.plankHeightOf(contentWidth), 1.0),
            reason: '搁板净高应 = plankHeightOf($contentWidth)='
                '${WishShelf.plankHeightOf(contentWidth).toStringAsFixed(1)}，'
                '实测净高 ${(plankSize.height - 14).toStringAsFixed(1)}'
                '（total ${plankSize.height.toStringAsFixed(1)} 含 margin 14）');
      }
      expect(find.byKey(const Key('wish_shelf_plank_3')), findsNothing,
          reason: '9 蛋 3 行，不应有第 4 条搁板');

      // Assert ③ 蛋图尺寸在 72~108 区间（iPhone 82 / iPad 108 封顶）。
      for (int i = 0; i < 9; i++) {
        final Size eggSize = tester.getSize(
            find.byKey(Key('wish_shelf_egg_image_qa_$i')));
        expect(eggSize.width, inInclusiveRange(72.0, 108.0),
            reason: '蛋图宽 ${eggSize.width} 必须在 72~108');
        expect(eggSize.height, inInclusiveRange(72.0, 108.0),
            reason: '蛋图高 ${eggSize.height} 必须在 72~108');
      }

      // Assert ④ 无溢出。
      expect(overflowErrors(tester), isEmpty,
          reason: '${vp.key} 展示架不得出现 RenderFlex 溢出');
    });
  }

  // =====================================================================
  // C. 反假绿：木隔板 errorBuilder 兜底（asset bundle 全失败）
  // =====================================================================
  testWidgets('木隔板 errorBuilder：asset 加载全失败时兜底纯色细条仍铺满、不崩、不白屏',
      (WidgetTester tester) async {
    await setViewport(tester, const Size(320, 568));
    const double contentWidth = 294.0;
    final List<WishShelfEgg> eggs = <WishShelfEgg>[
      WishShelfEgg(
        id: 'fb',
        asset: 'assets/wish_tree/never_exists.png',
        label: '兜底',
        onTap: () {},
      ),
    ];
    await tester.pumpWidget(DefaultAssetBundle(
      bundle: _AlwaysFailBundle(),
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: contentWidth + 18,
              child: WishShelf(
                eggs: eggs,
                emptyText: '空',
                emptyKey: const Key('qa_shelf_empty'),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    // 搁板节点在场（errorBuilder 子树），且尺寸铺满 —— 证明没白屏、没塌成 0。
    final Finder plank = find.byKey(const Key('wish_shelf_plank_0'));
    expect(plank, findsOneWidget, reason: '缺图时搁板节点仍必须在场');
    final Size plankSize = tester.getSize(plank);
    expect(plankSize.width, closeTo(contentWidth, 1.0),
        reason: '兜底细条仍须铺满内容宽');
    expect(plankSize.height - 14,
        closeTo(WishShelf.plankHeightOf(contentWidth), 1.0),
        reason: '兜底细条仍须保持同一净高（getSize 含 margin bottom 14）');
    // 蛋也有 errorBuilder，缺图时应画圆形兜底而非空白。
    expect(
        find.byKey(const Key('wish_shelf_egg_image_fb')), findsOneWidget,
        reason: '缺图时蛋图节点仍须在场');
    expect(overflowErrors(tester), isEmpty,
        reason: '缺图兜底路径不得引入 RenderFlex 溢出');
  });
}

/// 故意让所有 asset 加载失败的 bundle（仅本文件 errorBuilder 用例使用）。
class _AlwaysFailBundle extends AssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      throw FlutterError('QA forced asset failure: $key');

  @override
  void clear() {}
}
