import 'dart:async';
import 'dart:io' show File;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../database/local_database.dart';

class SyncResult {
  final bool success;
  final int pushedCount;
  final int pulledCount;
  final int conflictReviewCount;
  final String message;

  const SyncResult({
    required this.success,
    this.pushedCount = 0,
    this.pulledCount = 0,
    this.conflictReviewCount = 0,
    required this.message,
  });
}

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final LocalDatabase _db = LocalDatabase();
  StreamSubscription<List<ConnectivityResult>>? _connSub;
  bool _isSyncing = false;

  bool get isSyncing => _isSyncing;

  void startListening({
    required void Function(bool isOnline) onConnectivityChanged,
    required Future<void> Function() onSyncCompleted,
  }) {
    _connSub?.cancel();
    try {
      _connSub = Connectivity().onConnectivityChanged.listen((results) async {
        final online = results.any((r) => r != ConnectivityResult.none);
        onConnectivityChanged(online);
        if (online && SupabaseConfig.isConfigured && SupabaseConfig.client != null) {
          await syncNow();
          await onSyncCompleted();
        }
      });
    } catch (_) {
      // Safe fallback in environments/tests without connectivity plugin binding
    }
  }

  Future<bool> checkOnline() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  void dispose() {
    _connSub?.cancel();
  }

  /// Upload local receipt/proposal file to Supabase Storage if configured.
  Future<String?> uploadFile({
    required String bucket,
    required String localPath,
    required String remoteFileName,
  }) async {
    final client = SupabaseConfig.client;
    if (client == null || localPath.isEmpty) return null;
    try {
      final file = File(localPath);
      if (!await file.exists()) return null;
      await client.storage.from(bucket).upload(
            remoteFileName,
            file,
            fileOptions: const FileOptions(upsert: true),
          );
      return client.storage.from(bucket).getPublicUrl(remoteFileName);
    } catch (_) {
      return null;
    }
  }

  Future<SyncResult> syncNow({String orgId = 'org-bemft-2025'}) async {
    if (_isSyncing) {
      return const SyncResult(success: false, message: 'Sinkronisasi sedang berjalan...');
    }
    _isSyncing = true;

    try {
      final client = SupabaseConfig.client;
      if (!SupabaseConfig.isConfigured || client == null) {
        final total = await _db.countTotalActiveRecords();
        return SyncResult(
          success: true,
          pushedCount: 0,
          pulledCount: total,
          message: 'SQLite lokal aktif ($total catatan). Isi SUPABASE_URL & SUPABASE_ANON_KEY untuk sinkronisasi cloud.',
        );
      }

      if (client.auth.currentSession == null) {
        return const SyncResult(
          success: false,
          message: 'Mode tamu/offline: login akun Supabase untuk sinkronisasi cloud.',
        );
      }

      int pushed = 0;
      int conflicts = 0;

      // 1. Push pending records per table following PRD Section 8 conflict strategy
      for (final table in LocalDatabase.syncedTables) {
        final pending = await _db.getPendingRows(table);
        for (final row in pending) {
          final idKey = table == 'items' ? 'code' : 'id';
          final rowId = (row[idKey] ?? '').toString();
          try {
            if (table == 'transactions' || table == 'dues_payments') {
              // Append-only tables: insert only, never overwrite historical audit trail
              final payload = _sanitizeForSupabase(table, row);
              await client.from(table).upsert(payload, onConflict: 'id', ignoreDuplicates: true);
            } else if (table == 'attendance_records') {
              // Idempotent per (session_id, member_name)
              final payload = _sanitizeForSupabase(table, row);
              await client.from(table).upsert(payload, onConflict: 'id');
            } else if (table == 'loans') {
              // Re-check stock on server before confirming offline loan
              final payload = _sanitizeForSupabase(table, row);
              final itemCode = (row['item_code'] ?? '').toString();
              final requestedUnits = (row['units'] as num?)?.toInt() ?? 1;
              final remoteItem = await client
                  .from('items')
                  .select('available_units')
                  .eq('code', itemCode)
                  .maybeSingle();
              if (remoteItem != null &&
                  ((remoteItem['available_units'] as num?)?.toInt() ?? 0) < requestedUnits &&
                  payload['status'] == 'Dipinjam') {
                payload['status'] = 'Perlu ditinjau';
                conflicts++;
              }
              await client.from(table).upsert(payload, onConflict: 'id');
            } else {
              // LWW by updated_at
              final payload = _sanitizeForSupabase(table, row);
              await client.from(table).upsert(payload, onConflict: idKey);
            }
            await _db.markSynced(table, rowId);
            pushed++;
          } catch (_) {
            await _db.markFailed(table, rowId);
          }
        }
      }

      // 2. Pull latest data for active organization from Supabase
      int pulled = 0;
      for (final table in LocalDatabase.syncedTables) {
        try {
          final query = table == 'organizations'
              ? client.from(table).select().eq('id', orgId)
              : (table == 'event_participants' || table == 'event_rundowns' || table == 'attendance_records')
                  ? client.from(table).select()
                  : client.from(table).select().eq('org_id', orgId);

          final rows = List<Map<String, dynamic>>.from(await query);
          if (rows.isNotEmpty) {
            final idKey = table == 'items' ? 'code' : 'id';
            await _db.upsertBatch(
              table,
              rows,
              idSelector: (r) => r[idKey].toString(),
              syncStatus: 'synced',
            );
            pulled += rows.length;
          }
        } catch (_) {
          // Keep existing local SQLite rows if a single table pull fails
        }
      }

      return SyncResult(
        success: true,
        pushedCount: pushed,
        pulledCount: pulled,
        conflictReviewCount: conflicts,
        message: conflicts > 0
            ? 'Sinkronisasi SQLite ⇌ Supabase selesai ($pushed dikirim, $conflicts peminjaman perlu ditinjau).'
            : 'Sinkronisasi SQLite ⇌ Supabase berhasil! ($pushed dikirim, $pulled dimuat).',
      );
    } finally {
      _isSyncing = false;
    }
  }

  Map<String, dynamic> _sanitizeForSupabase(String table, Map<String, dynamic> raw) {
    final copy = Map<String, dynamic>.from(raw);
    for (final boolKey in ['is_priority', 'has_receipt', 'is_locked', 'push_enabled', 'wa_enabled', 'is_deleted']) {
      if (copy.containsKey(boolKey) && copy[boolKey] is int) {
        copy[boolKey] = copy[boolKey] == 1;
      }
    }
    return copy;
  }
}
