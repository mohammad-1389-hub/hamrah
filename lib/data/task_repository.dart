import '../models/task.dart';
import 'database_helper.dart';

/// عملیات ذخیره، ویرایش و حذف کارها در SQLite.
class TaskRepository {
  TaskRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  Future<List<Task>> getTasks(int userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'tasks',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'due_date ASC, priority DESC, created_at ASC',
    );
    return rows.map(Task.fromMap).toList();
  }

  Future<Task> insert(Task task, int userId) async {
    final db = await _dbHelper.database;
    final map = task.toMap()..['user_id'] = userId;
    final id = await db.insert('tasks', map);
    return task.copyWith(id: id);
  }

  Future<void> update(Task task) async {
    final db = await _dbHelper.database;
    await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<void> delete(int id) async {
    final db = await _dbHelper.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAll(int userId) async {
    final db = await _dbHelper.database;
    await db.delete('tasks', where: 'user_id = ?', whereArgs: [userId]);
  }
}
