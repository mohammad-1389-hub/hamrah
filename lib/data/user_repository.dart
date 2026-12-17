import '../models/task.dart';
import 'database_helper.dart';

/// عملیات حساب کاربری در SQLite.
class UserRepository {
  UserRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  Future<AppUser?> findById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }

  Future<AppUser?> findByIdentifier(String identifier) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'users',
      where: 'identifier = ?',
      whereArgs: [identifier],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }

  Future<AppUser> create(AppUser user) async {
    final db = await _dbHelper.database;
    final id = await db.insert('users', user.toMap());
    return user.copyWith(id: id);
  }

  Future<void> update(AppUser user) async {
    final db = await _dbHelper.database;
    await db.update(
      'users',
      {'name': user.name},
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }
}
