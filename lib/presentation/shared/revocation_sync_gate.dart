/// 吊销同步的 UI 触发点（App 壳级，**不参与解锁判定**）。
///
/// 触发时机：冷启动首帧后一次 + 每次从后台回前台一次。
///
/// 三重保险：
///  ① 只有本机确实持有 `redeemSerial` 票据才发网络请求 —— 免费用户 / 测试宿主零请求；
///  ② 同步器内部吞掉所有网络异常，拉取失败绝不改动权益；
///  ③ **C69**：命中吊销名单必须先弹窗说明「订单已退款，权益已撤销」，
///     用户点确认后才清票据；取消 / 弹窗失败则本次什么都不做，下次联网再提示。
library revocation_sync_gate;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sunflower_time/core/di/providers.dart';
import 'package:sunflower_time/core/i18n/app_locale_controller.dart';
import 'package:sunflower_time/l10n/generated/app_localizations.dart'
    show AppLocalizations, lookupAppLocalizations;

class RevocationSyncGate extends ConsumerStatefulWidget {
  const RevocationSyncGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<RevocationSyncGate> createState() => _RevocationSyncGateState();
}

class _RevocationSyncGateState extends ConsumerState<RevocationSyncGate>
    with WidgetsBindingObserver {
  bool _running = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeSync());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _maybeSync();
  }

  /// best-effort 同步：任何异常都吞掉，绝不影响当前页面 / 解锁。
  Future<void> _maybeSync() async {
    if (_running || !mounted) return;
    _running = true;
    try {
      final service = ref.read(revocationSyncServiceProvider);
      // 没有激活码票据 ⇒ 连网络请求都不发（离线路径零影响）。
      if (!await service.hasRedeemTicket()) return;
      if (!mounted) return; // async gap 后必须重新确认，避免用失效 context。
      // 本 Gate 包在 MaterialApp 之外，context 没有 Localizations 祖先；
      // 文案统一走运行期 locale 单点，保证中英用户都看到正确语言。
      final AppLocalizations text =
          lookupAppLocalizations(AppLocaleController.current);
      await service.syncNow(
        confirmRevocation: (int serial) => _confirmRevocation(text),
      );
    } catch (_) {
      // 同步失败 = 什么都没发生；解锁仍由本地验签决定。
    } finally {
      _running = false;
    }
  }

  /// 明确告知用户后再清票据（C69）。返回 false 时票据原样保留。
  Future<bool> _confirmRevocation(AppLocalizations text) async {
    if (!mounted) return false;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(text.premium_revoked_dialog_title),
        content: Text(text.premium_revoked_dialog_body),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child:
                Text(MaterialLocalizations.of(dialogContext).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(text.premium_revoked_dialog_confirm),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
