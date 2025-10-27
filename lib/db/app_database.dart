import 'dart:async';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// จัดการฐานข้อมูล SQLite (เปิด / สร้างตาราง / อัปเกรดสคีมา)
class AppDatabase {
  static final AppDatabase _instance = AppDatabase._internal();
  factory AppDatabase() => _instance;
  AppDatabase._internal();

  static Database? _db;

  // ---- ปรับเวอร์ชันเมื่อมีการเปลี่ยน schema ----
  static const _dbName = 'map_projection_address.db';
  static const _dbVersion = 3; // ← ปัจจุบัน v3 (มี moo/road แล้ว)

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB(_dbName);
    return _db!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, fileName);
    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // ========== CREATE ==========
  FutureOr<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE addresses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        houseNumber TEXT NOT NULL,
        subDistrict TEXT NOT NULL,
        district TEXT NOT NULL,
        province TEXT NOT NULL,
        postalCode TEXT NOT NULL,
        moo TEXT,                -- optional
        road TEXT,               -- optional
        latitude REAL,           -- optional
        longitude REAL,          -- optional
        isFavorite INTEGER NOT NULL DEFAULT 0,
        createdAt INTEGER NOT NULL, -- millisecondsSinceEpoch
        updatedAt INTEGER NOT NULL  -- millisecondsSinceEpoch
      );
    ''');

    // ดัชนีที่ใช้บ่อย (ช่วยให้ sort/filter เร็วขึ้น)
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_addresses_createdAt ON addresses(createdAt DESC);');
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_addresses_isFavorite ON addresses(isFavorite);');
  }

  // ========== UPGRADE ==========
  FutureOr<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // v2: เพิ่มพิกัด (ถ้ายังไม่มี)
    if (oldVersion < 2) {
      await _addColumnIfNotExists(db, 'addresses', 'latitude', 'REAL');
      await _addColumnIfNotExists(db, 'addresses', 'longitude', 'REAL');
    }
    // v3: เพิ่ม moo/road (ถ้ายังไม่มี)
    if (oldVersion < 3) {
      await _addColumnIfNotExists(db, 'addresses', 'moo', 'TEXT');
      await _addColumnIfNotExists(db, 'addresses', 'road', 'TEXT');
    }

    // สร้าง index เผื่อฐานเก่าที่ไม่มี
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_addresses_createdAt ON addresses(createdAt DESC);');
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_addresses_isFavorite ON addresses(isFavorite);');
  }

  /// เพิ่มคอลัมน์แบบปลอดภัย: ตรวจ schema ก่อนค่อย ALTER
  Future<void> _addColumnIfNotExists(
    Database db,
    String table,
    String column,
    String type,
  ) async {
    final info = await db.rawQuery('PRAGMA table_info($table);');
    final exists = info.any((row) => row['name'] == column);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $type;');
    }
  }
}
