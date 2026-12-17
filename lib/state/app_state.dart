import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/task_repository.dart';
import '../data/user_repository.dart';
import '../models/task.dart';
import '../services/auth_service.dart';
import '../utils/formatters.dart' show isSameDay;

/// وضعیت مرکزی برنامه: کاربر واردشده، کارها و تنظیمات.
class AppState extends ChangeNotifier {
  AppState({required this.taskRepository, required this.userRepository});

  final TaskRepository taskRepository;
  final UserRepository userRepository;

  static const GeoPoint defaultOrigin = GeoPoint(lat: 35.6892, lng: 51.3890);
  static const String defaultOriginLabel = 'مرکز تهران (پیش‌فرض)';

  static const String _kSession = 'session_user_id';
  static const String _kNotifications = 'notifications_enabled';
  static const String _kOriginLat = 'origin_lat';
  static const String _kOriginLng = 'origin_lng';
  static const String _kOriginLabel = 'origin_label';

  SharedPreferences? _prefs;
  AppUser? user;
  List<Task> tasks = [];
  bool notificationsEnabled = true;
  GeoPoint origin = defaultOrigin;
  String originLabel = defaultOriginLabel;
  bool hasCustomOrigin = false;

  bool get isLoggedIn => user != null;

  Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<void> init() async {
    final prefs = await _ensurePrefs();
    notificationsEnabled = prefs.getBool(_kNotifications) ?? true;

    final savedLat = prefs.getDouble(_kOriginLat);
    final savedLng = prefs.getDouble(_kOriginLng);
    if (savedLat != null && savedLng != null) {
      origin = GeoPoint(lat: savedLat, lng: savedLng);
      originLabel = prefs.getString(_kOriginLabel) ?? 'مبدا انتخاب‌شده';
      hasCustomOrigin = true;
    }

    final userId = prefs.getInt(_kSession);
    if (userId != null) {
      user = await userRepository.findById(userId);
      if (user != null) await _loadTasks();
    }
  }

  Future<void> _loadTasks() async {
    final u = user;
    if (u?.id == null) {
      tasks = [];
      return;
    }
    tasks = _sorted(await taskRepository.getTasks(u!.id!));
  }

  List<Task> _sorted(List<Task> list) {
    final copy = List<Task>.from(list);
    copy.sort((a, b) {
      final d = a.dueDate.compareTo(b.dueDate);
      if (d != 0) return d;
      final p = b.priority.compareTo(a.priority);
      if (p != 0) return p;
      return a.createdAt.compareTo(b.createdAt);
    });
    return copy;
  }

  // ---------------------------- احراز هویت ----------------------------

  Future<String?> register({
    required String name,
    required String identifier,
    required String password,
  }) async {
    final prefs = await _ensurePrefs();
    final normalized = AuthService.normalizeIdentifier(identifier);
    final existing = await userRepository.findByIdentifier(normalized);
    if (existing != null) return 'این ایمیل یا شماره قبلاً ثبت شده است.';

    final created = await userRepository.create(AppUser(
      name: name.trim(),
      identifier: normalized,
      passwordHash: AuthService.hashPassword(password),
      createdAt: DateTime.now(),
    ));
    user = created;
    tasks = [];
    await prefs.setInt(_kSession, created.id!);
    notifyListeners();
    return null;
  }

  Future<String?> login({
    required String identifier,
    required String password,
  }) async {
    final prefs = await _ensurePrefs();
    final normalized = AuthService.normalizeIdentifier(identifier);
    final found = await userRepository.findByIdentifier(normalized);
    if (found == null) return 'حسابی با این مشخصات پیدا نشد.';
    if (found.passwordHash != AuthService.hashPassword(password)) {
      return 'رمز عبور درست نیست.';
    }
    user = found;
    await prefs.setInt(_kSession, found.id!);
    await _loadTasks();
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    final prefs = await _ensurePrefs();
    await prefs.remove(_kSession);
    user = null;
    tasks = [];
    notifyListeners();
  }

  Future<void> updateName(String name) async {
    final u = user;
    if (u == null) return;
    final updated = u.copyWith(name: name.trim());
    await userRepository.update(updated);
    user = updated;
    notifyListeners();
  }

  // ------------------------------ کارها ------------------------------

  Future<void> addTask(Task task) async {
    final u = user;
    if (u?.id == null) return;
    final saved = await taskRepository.insert(task, u!.id!);
    tasks = _sorted([...tasks, saved]);
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await taskRepository.update(task);
    tasks = _sorted(
      tasks.map((t) => t.id == task.id ? task : t).toList(),
    );
    notifyListeners();
  }

  Future<void> deleteTask(Task task) async {
    // اول از لیست حذف می‌کنیم تا Dismissible در همان فریم از درخت خارج شود.
    tasks = tasks.where((t) => t.id != task.id).toList();
    notifyListeners();
    if (task.id != null) await taskRepository.delete(task.id!);
  }

  Future<void> toggleDone(Task task) async {
    final updated = task.isDone
        ? task.copyWith(isDone: false, clearCompletedAt: true)
        : task.copyWith(isDone: true, completedAt: DateTime.now());
    await updateTask(updated);
  }

  Future<void> deleteAllTasks() async {
    final u = user;
    if (u?.id == null) return;
    await taskRepository.deleteAll(u!.id!);
    tasks = [];
    notifyListeners();
  }

  List<Task> tasksForDay(DateTime day) =>
      tasks.where((t) => isSameDay(t.dueDate, day)).toList();

  // ---------------------------- تنظیمات ----------------------------

  Future<void> setNotifications(bool enabled) async {
    final prefs = await _ensurePrefs();
    notificationsEnabled = enabled;
    await prefs.setBool(_kNotifications, enabled);
    notifyListeners();
  }

  Future<void> setOrigin(GeoPoint point, {String label = 'مبدا انتخاب‌شده'}) async {
    final prefs = await _ensurePrefs();
    origin = point;
    originLabel = label;
    hasCustomOrigin = true;
    await prefs.setDouble(_kOriginLat, point.lat);
    await prefs.setDouble(_kOriginLng, point.lng);
    await prefs.setString(_kOriginLabel, label);
    notifyListeners();
  }
}
