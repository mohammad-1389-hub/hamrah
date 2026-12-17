import 'task.dart';

/// یک ایستگاه در مسیر پیشنهادی.
class PlanStop {
  final Task task;

  /// شماره ترتیب در همان مسیر (از ۱).
  final int order;

  /// فاصله از ایستگاه قبلی (یا مبدا حرکت) بر حسب کیلومتر.
  final double distanceFromPrevKm;

  /// زمان تقریبی رفتن از ایستگاه قبلی تا این ایستگاه (دقیقه).
  final int travelMinutesFromPrev;

  /// چند دقیقه بعد از شروع برنامه باید به این ایستگاه برسیم.
  final int arrivalOffsetMinutes;

  const PlanStop({
    required this.task,
    required this.order,
    required this.distanceFromPrevKm,
    required this.travelMinutesFromPrev,
    required this.arrivalOffsetMinutes,
  });
}

/// یک گروه از کارهای نزدیک به هم که در یک مسیر انجام می‌شوند.
class TaskCluster {
  final List<PlanStop> stops;

  /// مسافت کل مسیر شامل رفت از مبدا و برگشت به مبدا.
  final double routeDistanceKm;

  /// زمان رانندگی/جابه‌جایی کل مسیر (دقیقه).
  final int travelMinutes;

  /// جمع زمان خود کارها (دقیقه).
  final int tasksMinutes;

  /// اگر هر کار را جداگانه انجام می‌دادیم، چقدر مسافت داشت.
  final double baselineDistanceKm;

  /// صرفه‌جویی مسافت (کیلومتر).
  final double savedKm;

  /// صرفه‌جویی زمان (دقیقه).
  final int savedMinutes;

  final GeoPoint centroid;

  const TaskCluster({
    required this.stops,
    required this.routeDistanceKm,
    required this.travelMinutes,
    required this.tasksMinutes,
    required this.baselineDistanceKm,
    required this.savedKm,
    required this.savedMinutes,
    required this.centroid,
  });

  int get stopCount => stops.length;

  bool get isGrouped => stops.length > 1;

  /// زمان کل این مسیر با احتساب توقف‌ها.
  int get totalMinutes => travelMinutes + tasksMinutes + stops.length * 2;
}

/// خروجی الگوریتم هوشمند برای یک روز.
class DailyPlan {
  /// گروه‌های دارای موقعیت مکانی (اول گروه‌های چندکاری).
  final List<TaskCluster> clusters;

  /// کارهای بدون موقعیت مکانی.
  final List<Task> withoutLocation;

  final double savedKm;
  final int savedMinutes;
  final double totalDistanceKm;
  final int totalMinutes;
  final int totalTasks;

  /// ساعت پیشنهادی شروع برنامه.
  final DateTime startTime;

  /// تعداد کارهایی که در یک نوبت با هم انجام می‌شوند.
  final int groupedTasks;
  final int groupedTripsSaved;

  const DailyPlan({
    required this.clusters,
    required this.withoutLocation,
    required this.savedKm,
    required this.savedMinutes,
    required this.totalDistanceKm,
    required this.totalMinutes,
    required this.totalTasks,
    required this.startTime,
    required this.groupedTasks,
    required this.groupedTripsSaved,
  });

  bool get isEmpty => clusters.isEmpty && withoutLocation.isEmpty;
  bool get hasSavings => savedMinutes > 0 || savedKm > 0;
}
