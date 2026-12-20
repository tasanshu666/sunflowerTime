/// 联网吊销名单同步（Android 官网直供版）——**纯 Dart，零 Flutter / 零平台依赖**。
///
/// ## 红线（不可破）
///  1. **离线可用优先**：解锁判定永远是本地验签，本服务**不在解锁必经路径**；
///     拉取失败 / 超时 / 脏响应一律吞掉并返回 [RevocationSyncOutcome.skippedOffline]，
///     绝不清除票据、绝不抛异常、绝不改变当前权益。
///  2. **只认 serial**：服务端名单只含签发序号，命中本机票据序号才动作。
///  3. **C69 不静默删用户数据**：命中后必须先经 [confirmRevocation] 回调取得
///     用户明确确认（UI 负责弹窗说明「订单已退款，权益已撤销」）；未确认就
///     返回 [RevocationSyncOutcome.awaitingConfirmation]，**绝不清除票据**。
///  4. **失败安全**：清票据 / 刷新内存态任一步抛异常都只记 [failed] 结果，不外抛。
///
/// 端口全部是抽象接口，单测用内存假实现即可，无需 flutter / http / 安全区。
library revocation_sync_service;

/// 服务端 `GET /v1/redeem/revoked` 的解析结果。
///
/// [ok] 为 false 表示网络失败 / 服务端错误 / 响应不合法 —— 调用方必须整体跳过，
/// 不能把空名单当成「没有吊销」来做任何破坏性动作。
class RevokedSerialSnapshot {
  const RevokedSerialSnapshot({
    this.ok = false,
    this.serials = const <int>{},
    this.serverTime = '',
  });

  /// 本次拉取是否成功（false ⇒ 一律跳过，不做任何判断）。
  final bool ok;

  /// 已吊销的激活码签发序号（服务端只返回 serial，不含码 / 订单号）。
  final Set<int> serials;

  /// 服务端游标（下次请求原样回传，用于增量拉取）。
  final String serverTime;
}

/// 端口①：拉取吊销名单（data 层 HTTP 客户端实现）。
abstract interface class RevokedSerialSource {
  Future<RevokedSerialSnapshot> fetchRevokedSerials({String? since});
}

/// 端口②：读取 / 清除本地票据。
///
/// 生产实现由 DI 层用权益仓储适配：清除走 `repository.clear()`，
/// 委托安全区 `SecureEntitlementStore.clear()` 只删四个 `iap.*` 键，
/// **绝不**调用任何全库清理（会误删家长 PIN 等无关数据）。
abstract interface class RevocableTicketStore {
  Future<int?> readRedeemSerial();

  Future<void> clear();
}

/// 同步结局（UI 可据 [RevocationSyncOutcome] 决定是否提示用户）。
enum RevocationSyncOutcome {
  /// 没联网 / 拉取失败 / 响应不合法：本次什么都没做。
  skippedOffline,

  /// 拉取成功，本机无票据或序号未命中：权益保持原样。
  noRevocation,

  /// 命中且已弹窗，但用户未确认：票据**未清除**，下次联网会再提示。
  awaitingConfirmation,

  /// 用户确认后已清除票据并刷新权益内存态。
  revoked,

  /// 清除 / 刷新过程异常：不抛，UI 可提示重试。
  failed,
}

/// 一次同步的结果载体（失败也返回结果对象，永不裸抛）。
class RevocationSyncResult {
  const RevocationSyncResult({
    required this.outcome,
    this.serial,
    this.serverTime = '',
  });

  final RevocationSyncOutcome outcome;

  /// 命中的本机票据序号（仅 [awaitingConfirmation] / [revoked] 有值）。
  final int? serial;

  /// 最近一次成功拉取的服务端游标。
  final String serverTime;

  bool get isRevoked => outcome == RevocationSyncOutcome.revoked;
}

/// 联网吊销同步器。
class RevocationSyncService {
  RevocationSyncService({
    required RevokedSerialSource source,
    required RevocableTicketStore store,
    required Future<void> Function() refresh,
  })  : _source = source,
        _store = store,
        _refresh = refresh;

  final RevokedSerialSource _source;
  final RevocableTicketStore _store;
  final Future<void> Function() _refresh;

  /// 最近一次成功拉取的游标（进程内保存；重启后从头拉，幂等且名单很小）。
  String _since = '';

  /// 本机是否持有激活码票据（无票据 ⇒ 上层可完全不发网络请求）。
  ///
  /// 任何读取异常都按「无票据」处理，绝不抛。
  Future<bool> hasRedeemTicket() async {
    try {
      return await _store.readRedeemSerial() != null;
    } catch (_) {
      return false;
    }
  }

  /// 执行一次 best-effort 同步。
  ///
  /// [confirmRevocation] 由 UI 注入：返回 true 才允许清除票据。默认实现恒返回
  /// false —— 即**没有明确确认就永远不会删用户数据**（C69 硬保证）。
  Future<RevocationSyncResult> syncNow({
    Future<bool> Function(int serial)? confirmRevocation,
  }) async {
    final RevokedSerialSnapshot snapshot;
    try {
      snapshot = await _source.fetchRevokedSerials(
        since: _since.isEmpty ? null : _since,
      );
    } catch (_) {
      return const RevocationSyncResult(
        outcome: RevocationSyncOutcome.skippedOffline,
      );
    }
    if (!snapshot.ok) {
      return RevocationSyncResult(
        outcome: RevocationSyncOutcome.skippedOffline,
        serverTime: snapshot.serverTime,
      );
    }
    if (snapshot.serverTime.isNotEmpty) _since = snapshot.serverTime;

    final int? serial;
    try {
      serial = await _store.readRedeemSerial();
    } catch (_) {
      return RevocationSyncResult(
        outcome: RevocationSyncOutcome.noRevocation,
        serverTime: snapshot.serverTime,
      );
    }
    if (serial == null || !snapshot.serials.contains(serial)) {
      return RevocationSyncResult(
        outcome: RevocationSyncOutcome.noRevocation,
        serverTime: snapshot.serverTime,
      );
    }

    final Future<bool> Function(int serial) confirm =
        confirmRevocation ?? _denyConfirmation;
    bool confirmed = false;
    try {
      confirmed = await confirm(serial);
    } catch (_) {
      confirmed = false;
    }
    if (!confirmed) {
      return RevocationSyncResult(
        outcome: RevocationSyncOutcome.awaitingConfirmation,
        serial: serial,
        serverTime: snapshot.serverTime,
      );
    }

    try {
      await _store.clear();
      await _refresh();
    } catch (_) {
      return RevocationSyncResult(
        outcome: RevocationSyncOutcome.failed,
        serial: serial,
        serverTime: snapshot.serverTime,
      );
    }
    return RevocationSyncResult(
      outcome: RevocationSyncOutcome.revoked,
      serial: serial,
      serverTime: snapshot.serverTime,
    );
  }

  /// 默认拒绝确认：没有 UI 明确点头就绝不清除（C69）。
  Future<bool> _denyConfirmation(int serial) async => false;
}
