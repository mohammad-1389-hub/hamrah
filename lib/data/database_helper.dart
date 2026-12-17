import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// مدیریت اتصال به پایگاه داده محلی SQLite.
///
/// روی اندروید و iOS از درایور پیش‌فرض sqflite استفاده می‌شود و روی
/// ویندوز/لینوکس (برای اجرای آزمایشی روی کامپیوتر) از sqflite_common_ffi.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static bool _ffiReady = false;
  Database? _db;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null) return existing;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
      if (!_ffiReady) {
        sqfliteFfiInit();
        databaseFactory = databaseFactoryFfi;
        _ffiReady = true;
      }
    }
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'hamrah.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        identifier TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        address TEXT NOT NULL DEFAULT '',
        lat REAL,
        lng REAL,
        priority INTEGER NOT NULL DEFAULT 2,
        duration_minutes INTEGER NOT NULL DEFAULT 30,
        due_date TEXT NOT NULL,
        is_done INTEGER NOT NULL DEFAULT 0,
        completed_at TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_tasks_user ON tasks (user_id)');
  }
}
