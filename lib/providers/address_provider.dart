import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../db/app_database.dart';
import '../models/map_address.dart';

// 🔹 Provider สำหรับจัดการ state, CRUD, และฟีเจอร์พิเศษ
class AddressProvider extends ChangeNotifier {
  final _table = 'addresses';
  final AppDatabase _db = AppDatabase();

  List<MapAddress> _items = [];
  bool _showFavoritesOnly = false; // [NEW 1] toggle filter
  bool _isSelectionMode = false; // [NEW 5] multi-delete mode
  final Set<int> _selectedIds = {}; // เก็บ id ที่เลือกไว้

  // getter สำหรับแสดงเฉพาะ favorite หรือทั้งหมด
  List<MapAddress> get items =>
      _showFavoritesOnly ? _items.where((e) => e.isFavorite).toList() : _items;

  int get totalCount => _items.length;
  bool get isSelectionMode => _isSelectionMode;
  Set<int> get selectedIds => _selectedIds;
  bool get showFavoritesOnly => _showFavoritesOnly;

  // 📥 ดึงข้อมูลทั้งหมดจากฐานข้อมูล
  Future<void> fetchAll() async {
    final db = await _db.database;
    final maps = await db.query(_table, orderBy: 'createdAt DESC');
    _items = maps.map((m) => MapAddress.fromMap(m)).toList();
    notifyListeners();
  }

// ➕ เพิ่มข้อมูลใหม่
  Future<int> insert(MapAddress a) async {
    final db = await _db.database;
    final id = await db.insert(_table, a.toMap());
    await fetchAll();
    return id;
  }

  // ✏️ แก้ไขข้อมูลเดิม
  Future<int> update(MapAddress a) async {
    final db = await _db.database;
    final rows = await db.update(
        _table, a.copyWith(updatedAt: DateTime.now()).toMap(),
        where: 'id = ?', whereArgs: [a.id]);
    await fetchAll();
    return rows;
  }

  // ❌ ลบรายการเดียว
  Future<int> delete(int id) async {
    final db = await _db.database;
    final rows = await db.delete(_table, where: 'id = ?', whereArgs: [id]);
    await fetchAll();
    return rows;
  }

  // 🗑️ [NEW 5] ลบหลายรายการพร้อมกัน
  Future<int> deleteMany(Iterable<int> ids) async {
    if (ids.isEmpty) return 0;
    final db = await _db.database;
    final rows = await db.delete(_table,
        where: 'id IN (${List.filled(ids.length, '?').join(',')})',
        whereArgs: ids.toList());
    _selectedIds.clear();
    _isSelectionMode = false;
    await fetchAll();
    return rows;
  }

  // ⭐ [NEW 1] เปลี่ยนสถานะ Favorite
  Future<void> toggleFavorite(MapAddress a) async {
    final updated =
        a.copyWith(isFavorite: !a.isFavorite, updatedAt: DateTime.now());
    await update(updated);
  }

  // ⚙️ ฟังก์ชันควบคุม UI
  void toggleFilterFavorites(bool value) {
    _showFavoritesOnly = value;
    notifyListeners();
  }

  void enterSelectionMode(int id) {
    _isSelectionMode = true;
    _selectedIds.add(id);
    notifyListeners();
  }

  void toggleSelect(int id) {
    if (_selectedIds.contains(id)) {
      _selectedIds.remove(id);
      if (_selectedIds.isEmpty) _isSelectionMode = false;
    } else {
      _isSelectionMode = true;
      _selectedIds.add(id);
    }
    notifyListeners();
  }

  void clearSelection() {
    _selectedIds.clear();
    _isSelectionMode = false;
    notifyListeners();
  }
}
