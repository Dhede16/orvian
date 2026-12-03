import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Hybrid SQLite store mirroring PRD tables with sync_status, updated_at, is_deleted.
class LocalDatabase {
  static final LocalDatabase _instance = LocalDatabase._internal();
  factory LocalDatabase() => _instance;
  LocalDatabase._internal();

  Database? _db;
  bool _initAttempted = false;

  bool get isAvailable => _db != null;

  static const List<String> syncedTables = [
    'organizations',
    'divisions',
    'members',
    'events',
    'event_participants',
    'event_rundowns',
    'proposals',
    'attendance_sessions',
    'attendance_records',
    'accounts',
    'transactions',
    'dues_payments',
    'reimbursements',
    'items',
    'loans',
    'broadcasts',
    'activity_logs',
  ];

  Future<void> init({bool inMemory = false}) async {
    if (_db != null || _initAttempted) return;
    _initAttempted = true;
    if (kIsWeb) return;

    try {
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        sqfliteFfiInit();
        databaseFactory = databaseFactoryFfi;
      }

      final dbPath = inMemory
          ? inMemoryDatabasePath
          : p.join(await getDatabasesPath(), 'orvian_offline.db');

      _db = await openDatabase(
        dbPath,
        version: 1,
        onCreate: (db, _) async {
          await _createTables(db);
        },
      );
    } catch (_) {
      // Widget test bindings without platform/FFI keep in-memory AppState seamlessly.
      _db = null;
    }
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS kv_store (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    // Normalized sync-ready local tables storing primary key + JSON payload + PRD sync columns
    for (final table in syncedTables) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $table (
          id TEXT PRIMARY KEY,
          payload TEXT NOT NULL,
          sync_status TEXT NOT NULL DEFAULT 'synced',
          updated_at TEXT NOT NULL,
          is_deleted INTEGER NOT NULL DEFAULT 0
        )
      ''');
    }
  }

  Future<void> setMeta(String key, String value) async {
    final db = _db;
    if (db == null) return;
    await db.insert(
      'kv_store',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getMeta(String key) async {
    final db = _db;
    if (db == null) return null;
    final rows = await db.query('kv_store', where: 'key = ?', whereArgs: [key]);
    if (rows.isEmpty) return null;
    return rows.first['value']?.toString();
  }

  Future<void> upsertRow(
    String table,
    String id,
    Map<String, dynamic> data, {
    String syncStatus = 'pending',
    bool isDeleted = false,
  }) async {
    final db = _db;
    if (db == null) return;
    final now = DateTime.now().toIso8601String();
    await db.insert(
      table,
      {
        'id': id,
        'payload': jsonEncode(data),
        'sync_status': syncStatus,
        'updated_at': (data['updated_at'] ?? now).toString(),
        'is_deleted': isDeleted ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertBatch(
    String table,
    List<Map<String, dynamic>> rows, {
    required String Function(Map<String, dynamic>) idSelector,
    String syncStatus = 'synced',
  }) async {
    final db = _db;
    if (db == null || rows.isEmpty) return;
    final batch = db.batch();
    final now = DateTime.now().toIso8601String();
    for (final row in rows) {
      batch.insert(
        table,
        {
          'id': idSelector(row),
          'payload': jsonEncode(row),
          'sync_status': syncStatus,
          'updated_at': (row['updated_at'] ?? now).toString(),
          'is_deleted': (row['is_deleted'] == true || row['is_deleted'] == 1) ? 1 : 0,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getActiveRows(String table) async {
    final db = _db;
    if (db == null) return [];
    final rows = await db.query(table, where: 'is_deleted = 0');
    return rows
        .map((row) => jsonDecode(row['payload'].toString()) as Map<String, dynamic>)
        .toList();
  }

  Future<List<Map<String, dynamic>>> getPendingRows(String table) async {
    final db = _db;
    if (db == null) return [];
    final rows = await db.query(
      table,
      where: "sync_status IN ('pending', 'failed')",
    );
    return rows.map((row) {
      final decoded = jsonDecode(row['payload'].toString()) as Map<String, dynamic>;
      return {
        ...decoded,
        'updated_at': row['updated_at'],
        'is_deleted': row['is_deleted'] == 1,
      };
    }).toList();
  }

  Future<int> countPendingAll() async {
    final db = _db;
    if (db == null) return 0;
    var total = 0;
    for (final table in syncedTables) {
      final res = await db.rawQuery(
        "SELECT COUNT(*) AS cnt FROM $table WHERE sync_status IN ('pending', 'failed')",
      );
      total += (res.first['cnt'] as int?) ?? 0;
    }
    return total;
  }

  Future<int> countTotalActiveRecords() async {
    final db = _db;
    if (db == null) return 0;
    var total = 0;
    for (final table in syncedTables) {
      final res = await db.rawQuery('SELECT COUNT(*) AS cnt FROM $table WHERE is_deleted = 0');
      total += (res.first['cnt'] as int?) ?? 0;
    }
    return total;
  }

  Future<void> markSynced(String table, String id) async {
    final db = _db;
    if (db == null) return;
    await db.update(
      table,
      {'sync_status': 'synced'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markFailed(String table, String id) async {
    final db = _db;
    if (db == null) return;
    await db.update(
      table,
      {'sync_status': 'failed'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// PRD Section 8: Local data is cleared when user logs out.
  Future<void> clearAll() async {
    final db = _db;
    if (db == null) return;
    final batch = db.batch();
    batch.delete('kv_store');
    for (final table in syncedTables) {
      batch.delete(table);
    }
    await batch.commit(noResult: true);
  }
}
