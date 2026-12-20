/// 联网吊销同步的纯领域测试（零 Flutter / 零 http / 零安全区）。
///
/// 钉死四条红线：离线不动作、只认 serial、未确认不删票据、异常不裸抛。
library revocation_sync_service_test;

import 'package:test/test.dart';

import 'package:sunflower_time/domain/services/revocation_sync_service.dart';

class _FakeSource implements RevokedSerialSource {
  _FakeSource(this._snapshots);

  final List<RevokedSerialSnapshot> _snapshots;
  final List<String?> sinceCalls = <String?>[];
  int _index = 0;

  @override
  Future<RevokedSerialSnapshot> fetchRevokedSerials({String? since}) async {
    sinceCalls.add(since);
    if (_index >= _snapshots.length) return const RevokedSerialSnapshot();
    return _snapshots[_index++];
  }
}

class _FakeStore implements RevocableTicketStore {
  _FakeStore(this.serial);

  int? serial;
  int clearCount = 0;
  bool throwOnClear = false;

  @override
  Future<int?> readRedeemSerial() async => serial;

  @override
  Future<void> clear() async {
    clearCount++;
    if (throwOnClear) throw StateError('secure storage unavailable');
    serial = null;
  }
}

void main() {
  group('RevocationSyncService', () {
    test('拉取失败 / 超时 → skippedOffline，票据与权益原样保留', () async {
      final _FakeSource source = _FakeSource(<RevokedSerialSnapshot>[
        const RevokedSerialSnapshot(ok: false),
      ]);
      final _FakeStore store = _FakeStore(1001);
      int refreshes = 0;
      final RevocationSyncService service = RevocationSyncService(
        source: source,
        store: store,
        refresh: () async => refreshes++,
      );

      final RevocationSyncResult result = await service.syncNow(
        confirmRevocation: (int serial) async => true,
      );

      expect(result.outcome, RevocationSyncOutcome.skippedOffline);
      expect(store.clearCount, 0);
      expect(refreshes, 0);
    });

    test('serial 未命中 → noRevocation，不删票据', () async {
      final _FakeSource source = _FakeSource(<RevokedSerialSnapshot>[
        const RevokedSerialSnapshot(
          ok: true,
          serials: <int>{2002},
          serverTime: 'cursor-1',
        ),
      ]);
      final _FakeStore store = _FakeStore(1001);
      final RevocationSyncService service = RevocationSyncService(
        source: source,
        store: store,
        refresh: () async => throw StateError('must not refresh'),
      );

      final RevocationSyncResult result = await service.syncNow();

      expect(result.outcome, RevocationSyncOutcome.noRevocation);
      expect(result.serverTime, 'cursor-1');
      expect(store.clearCount, 0);
    });

    test('命中但用户未确认 → awaitingConfirmation，票据**不删**（C69）', () async {
      final _FakeSource source = _FakeSource(<RevokedSerialSnapshot>[
        const RevokedSerialSnapshot(
          ok: true,
          serials: <int>{1001},
          serverTime: 'cursor-2',
        ),
      ]);
      final _FakeStore store = _FakeStore(1001);
      final RevocationSyncService service = RevocationSyncService(
        source: source,
        store: store,
        refresh: () async => throw StateError('must not refresh'),
      );

      final RevocationSyncResult result = await service.syncNow(
        confirmRevocation: (int serial) async => false,
      );

      expect(result.outcome, RevocationSyncOutcome.awaitingConfirmation);
      expect(result.serial, 1001);
      expect(store.clearCount, 0);
      expect(store.serial, 1001);
    });

    test('默认无确认回调 → 永不清除（C69 硬保证）', () async {
      final _FakeSource source = _FakeSource(<RevokedSerialSnapshot>[
        const RevokedSerialSnapshot(
          ok: true,
          serials: <int>{1001},
        ),
      ]);
      final _FakeStore store = _FakeStore(1001);
      final RevocationSyncService service = RevocationSyncService(
        source: source,
        store: store,
        refresh: () async => throw StateError('must not refresh'),
      );

      final RevocationSyncResult result = await service.syncNow();

      expect(result.outcome, RevocationSyncOutcome.awaitingConfirmation);
      expect(store.clearCount, 0);
    });

    test('用户确认 → 清票据 + 刷新，且下一轮带上 server_time 游标', () async {
      final _FakeSource source = _FakeSource(<RevokedSerialSnapshot>[
        const RevokedSerialSnapshot(
          ok: true,
          serials: <int>{1001},
          serverTime: 'cursor-3',
        ),
        const RevokedSerialSnapshot(
          ok: true,
          serials: <int>{},
          serverTime: 'cursor-4',
        ),
      ]);
      final _FakeStore store = _FakeStore(1001);
      int refreshes = 0;
      final RevocationSyncService service = RevocationSyncService(
        source: source,
        store: store,
        refresh: () async => refreshes++,
      );

      final RevocationSyncResult first = await service.syncNow(
        confirmRevocation: (int serial) async => true,
      );
      expect(first.outcome, RevocationSyncOutcome.revoked);
      expect(store.clearCount, 1);
      expect(store.serial, isNull);
      expect(refreshes, 1);

      await service.syncNow();
      expect(source.sinceCalls, <String?>[null, 'cursor-3']);
      expect(store.clearCount, 1); // 票据已清，不会重复删
    });

    test('清票据抛异常 → failed，不外抛也不重复刷新', () async {
      final _FakeSource source = _FakeSource(<RevokedSerialSnapshot>[
        const RevokedSerialSnapshot(ok: true, serials: <int>{1001}),
      ]);
      final _FakeStore store = _FakeStore(1001)..throwOnClear = true;
      int refreshes = 0;
      final RevocationSyncService service = RevocationSyncService(
        source: source,
        store: store,
        refresh: () async => refreshes++,
      );

      final RevocationSyncResult result = await service.syncNow(
        confirmRevocation: (int serial) async => true,
      );

      expect(result.outcome, RevocationSyncOutcome.failed);
      expect(refreshes, 0);
    });

    test('无票据时不发请求（hasRedeemTicket 守门）', () async {
      final _FakeSource source = _FakeSource(<RevokedSerialSnapshot>[]);
      final _FakeStore store = _FakeStore(null);
      final RevocationSyncService service = RevocationSyncService(
        source: source,
        store: store,
        refresh: () async {},
      );

      expect(await service.hasRedeemTicket(), isFalse);
      expect(source.sinceCalls, isEmpty);
    });
  });
}
