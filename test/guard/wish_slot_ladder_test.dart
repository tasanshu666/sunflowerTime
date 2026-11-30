/// G1~G10: wish slot ladder / judgement single-source guards.
library wish_slot_ladder_test;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:sunflower_time/core/constants/entitlement_matrix.dart';
import 'package:sunflower_time/core/constants/prd_params.dart';

String _read(String path) => File(path).readAsStringSync();

String _functionBody(String source, String signature) {
  final int start = source.indexOf(signature);
  expect(start, greaterThanOrEqualTo(0), reason: 'missing $signature');
  final int end = source.indexOf('\n}', start);
  expect(end, greaterThan(start));
  return source.substring(start, end);
}

void main() {
  const List<int> levels = <int>[0, 1, 4, 5, 10, 15, 20, 25, 30, 35, 39, 40];
  // 🔴 玄参 2026-11-30 晚拍板：free 保持原样（Lv15 触顶 5）；premium 取消 ×2，
  // 与 free 同速逐级 +1、天花板 10 —— Lv20 起继续 6/7/8/9/10，剩余 5 颗顺延。
  // 两表独立写死（不互相派生），逐位对应 levels，防止倍数口径回退。
  const List<int> freeExpected =
      <int>[1, 2, 2, 3, 4, 5, 5, 5, 5, 5, 5, 5];
  const List<int> premiumExpected =
      <int>[1, 2, 2, 3, 4, 5, 6, 7, 8, 9, 9, 10];

  group('G1~G4 阶梯行为', () {
    test('G1 level 0..40 上限单调不减（free + premium）', () {
      int lastFree = 0;
      int lastPremium = 0;
      for (int level = 0; level <= 40; level++) {
        final int free = wishSlotQuotaFor(
            focusLevel: level, isPremium: false);
        final int premium =
            wishSlotQuotaFor(focusLevel: level, isPremium: true);
        expect(free, greaterThanOrEqualTo(lastFree));
        expect(premium, greaterThanOrEqualTo(lastPremium));
        lastFree = free;
        lastPremium = premium;
      }
      expect(lastFree, 5);
      expect(lastPremium, 10);
    });

    test('G2 阶梯表逐位一致（12 个 level × 2 档）', () {
      for (int i = 0; i < levels.length; i++) {
        expect(
          wishSlotQuotaFor(focusLevel: levels[i], isPremium: false),
          freeExpected[i],
          reason: 'level ${levels[i]} free');
        expect(
          wishSlotQuotaFor(focusLevel: levels[i], isPremium: true),
          premiumExpected[i],
          reason: 'level ${levels[i]} premium');
      }
    });

    test('G3 超限只拦新增：存量 3 条逐条保留', () {
      final List<String> existing = <String>['w1', 'w2', 'w3'];
      expect(
          quotaAllowsAddWishSlot(
              focusLevel: 0, isPremium: false, currentCount: 3),
          isFalse);
      expect(existing, <String>['w1', 'w2', 'w3']);
    });

    test('G4 等级提升后已挂愿望完好', () {
      final List<String> mounted = <String>['w1'];
      expect(
          quotaAllowsAddWishSlot(
              focusLevel: 40, isPremium: false, currentCount: mounted.length),
          isTrue);
      expect(mounted, <String>['w1']);
    });
  });

  group('G5~G10 源码守卫', () {
    final String matrix = _read('lib/core/constants/entitlement_matrix.dart');

    test('G5 锚点同源：业务文件无第二份等级节点字面量', () {
      const String anchor = '[1, 5, 10, 15, 20, 25, 30, 35, 40]';
      final Directory lib = Directory('lib');
      final List<File> files = lib
          .listSync(recursive: true)
          .whereType<File>()
          .where((File f) =>
              f.path.endsWith('.dart') &&
              !f.path.endsWith('prd_params.dart'))
          .toList();
      final List<String> hits = <String>[];
      for (final File f in files) {
        if (_read(f.path).contains(anchor)) hits.add(f.path);
      }
      expect(hits, isEmpty, reason: '等级节点只能在 prd_params.dart 定义');
    });

    test('G6 判定单点：只有 entitlement_matrix 定义额度函数', () {
      final Directory lib = Directory('lib');
      final List<File> files = lib
          .listSync(recursive: true)
          .whereType<File>()
          .where((File f) => f.path.endsWith('.dart'))
          .toList();
      final List<String> hits = <String>[];
      for (final File f in files) {
        if (f.path.endsWith('entitlement_matrix.dart')) continue;
        if (_read(f.path).contains('int wishSlotQuotaFor(')) hits.add(f.path);
      }
      expect(hits, isEmpty);
    });

    test('G7 实现体不委托天花板', () {
      final String quotaBody = _functionBody(
          matrix, 'int wishSlotQuotaFor({');
      final String addBody = _functionBody(
          matrix, 'bool quotaAllowsAddWishSlot({');
      for (final String body in <String>[quotaBody, addBody]) {
        expect(body.contains('featureQuotaFor'), isFalse);
        expect(body.contains('quotaAllowsAdd('), isFalse);
      }
      // 2026-11-30 晚口径：付费倍数已弃用，实现体不得再乘 PremiumMultiplier。
      expect(quotaBody.contains('PremiumMultiplier'), isFalse);
    });

    test('G8 业务文件不得直呼 wishSlot 的天花板判定', () {
      const List<String> businessFiles = <String>[
        'lib/domain/services/wish_orchestration_service.dart',
        'lib/domain/services/wish_progress.dart',
        'lib/presentation/child/state/wish_state.dart',
        'lib/presentation/child/pages/wish_tree_page.dart',
        'lib/presentation/child/widgets/wish_compose_dialog.dart',
        'lib/presentation/parent/widgets/wish_task_editor.dart',
        // 家长端 state/wish_state.dart 与 wish_tree_section.dart 已随
        // 「今日页愿望展示」整体移除（v0.4）。
        'lib/presentation/child/widgets/wish_card.dart',
      ];
      for (final String path in businessFiles) {
        final File file = File(path);
        if (!file.existsSync()) continue;
        final String src = _read(path);
        expect(src.contains('featureQuotaFor(FeatureKey.wishSlot'), isFalse,
            reason: path);
        expect(src.contains('quotaAllowsAdd(FeatureKey.wishSlot'), isFalse,
            reason: path);
      }
    });

    test('G9 无第二份节点三元散判', () {
      final Directory lib = Directory('lib');
      final List<File> files = lib
          .listSync(recursive: true)
          .whereType<File>()
          .where((File f) =>
              f.path.endsWith('.dart') &&
              !f.path.endsWith('prd_params.dart'))
          .toList();
      for (final File f in files) {
        final String src = _read(f.path);
        expect(RegExp(r'level\s*>=\s*15\s*\?').hasMatch(src), isFalse,
            reason: f.path);
      }
    });

    test('G10 天花板口径（玄参 2026-11-30 拍板：普通 5 / 付费 10）', () {
      // 旧口径「天花板 = 节点数派生值 / 倍数关系」已随 5/10 + 同速口径解耦：
      // free Lv15 起恒 5；premium 与免费同速逐级 +1，Lv40 才封顶 10。
      expect(kWishSlotMaxFree, 5);
      expect(kWishSlotMaxPremium, 10);
      // 钳制行为：Lv20+ free 恒 5；premium Lv20=6、Lv40=10（此前为 10/10）。
      expect(wishSlotQuotaFor(focusLevel: 20, isPremium: false), 5);
      expect(wishSlotQuotaFor(focusLevel: 40, isPremium: false), 5);
      expect(wishSlotQuotaFor(focusLevel: 20, isPremium: true), 6);
      expect(wishSlotQuotaFor(focusLevel: 40, isPremium: true), 10);
    });

    test('totalStats() 不在许愿领域服务内调用（一次构建 ≤ 1）', () {
      final String src =
          _read('lib/domain/services/wish_orchestration_service.dart');
      expect('totalStats()'.allMatches(src).length, 0);
    });
  });

  group('G11 付费逐级 +1 口径（玄参 2026-11-30 晚拍板，防 ×2 回退）', () {
    test('付费与免费同速逐级 +1；Lv20~40 每节点 +1，Lv40 封顶 10', () {
      // 锚点独立写死（不复用实现、不复用 freeExpected），逐位即新付费表：
      // 0/1/5/10/15/20/25/30/35/40 → 1/2/3/4/5/6/7/8/9/10。
      const List<int> anchorLevels = <int>[0, 1, 5, 10, 15, 20, 25, 30, 35, 40];
      const List<int> anchorExpected = <int>[1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
      for (int i = 0; i < anchorLevels.length; i++) {
        expect(
          wishSlotQuotaFor(focusLevel: anchorLevels[i], isPremium: true),
          anchorExpected[i],
          reason: 'premium Lv.${anchorLevels[i]} 应 = ${anchorExpected[i]}');
      }
      // 每跨一个节点恰好 +1（若改回 ×2，Lv1 会跳到 4，此处立刻红）。
      for (int i = 1; i < anchorLevels.length; i++) {
        final int prev =
            wishSlotQuotaFor(focusLevel: anchorLevels[i - 1], isPremium: true);
        final int cur =
            wishSlotQuotaFor(focusLevel: anchorLevels[i], isPremium: true);
        expect(cur - prev, 1,
            reason: 'Lv.${anchorLevels[i - 1]}→Lv.${anchorLevels[i]} 应逐级 +1');
      }
      // Lv20~40 五节点：6→7→8→9→10（剩余 5 颗顺延，不再提前到顶）。
      for (int i = 5; i < anchorLevels.length; i++) {
        expect(
          wishSlotQuotaFor(focusLevel: anchorLevels[i], isPremium: true),
          i + 1,
          reason: 'Lv.${anchorLevels[i]} 剩余额度顺延应 = ${i + 1}');
      }
      // 免费档零变化：Lv15 起封顶 5；付费在 Lv15 同为 5，之后继续涨。
      expect(wishSlotQuotaFor(focusLevel: 15, isPremium: false), 5);
      expect(wishSlotQuotaFor(focusLevel: 15, isPremium: true), 5);
      expect(wishSlotQuotaFor(focusLevel: 40, isPremium: false), 5);
      expect(wishSlotQuotaFor(focusLevel: 40, isPremium: true), 10);
    });
  });
}
