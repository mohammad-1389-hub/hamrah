import 'dart:math' as math;

import '../models/plan.dart';
import '../models/task.dart';

/// الگوریتم هوشمند HAMRAH.
///
/// ۱) کارهای دارای موقعیت را بر اساس اولویت مرتب می‌کند.
/// ۲) کارهایی را که فاصله‌شان تا مرکز گروه کمتر از [clusterRadiusKm] است
///    در یک گروه (یک مسیر) قرار می‌دهد.
/// ۳) داخل هر گروه، ترتیب مراجعه را با «نزدیک‌ترین همسایه» و کمی
///    اولویت‌بندی انتخاب می‌کند.
/// ۴) مسافت و زمان مسیر بهینه را با حالت «هر کار جداگانه» مقایسه می‌کند
///    و میزان صرفه‌جویی را حساب می‌کند.
class PlannerService {
  PlannerService._();

  /// شعاع هم‌پوشانی: دو مکان نزدیک‌تر از این فاصله در یک گروه قرار می‌گیرند.
  static const double clusterRadiusKm = 1.5;

  /// سرعت متوسط حرکت درون‌شهری (کیلومتر بر ساعت).
  static const double urbanSpeedKmh = 22.0;

  /// زمان ثابت توقف/ورود و خروج برای هر ایستگاه (دقیقه).
  static const int stopOverheadMinutes = 2;

  /// فاصله بین دو نقطه روی کره زمین (کیلومتر) با فرمول هاورساین.
  static double haversineKm(GeoPoint a, GeoPoint b) {
    const earthRadiusKm = 6371.0;
    final dLat = _rad(b.lat - a.lat);
    final dLng = _rad(b.lng - a.lng);
    final lat1 = _rad(a.lat);
    final lat2 = _rad(b.lat);
    final h = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) * math.cos(lat2) * math.sin(dLng / 2) * math.sin(dLng / 2);
    return 2 * earthRadiusKm * math.asin(math.sqrt(h.clamp(0.0, 1.0)));
  }

  static double _rad(double deg) => deg * math.pi / 180.0;

  /// تبدیل مسافت به زمان تقریبی جابه‌جایی در شهر (دقیقه).
  static int travelMinutesFor(double km) {
    if (km < 0.05) return 0;
    return math.max(1, (km / urbanSpeedKmh * 60).round());
  }

  /// ساخت برنامه پیشنهادی.
  ///
  /// [includeCompleted] اگر true باشد کارهای انجام‌شده هم در محاسبه
  /// صرفه‌جویی شرکت می‌کنند (برای صفحه گزارش).
  static DailyPlan buildPlan({
    required List<Task> tasks,
    required GeoPoint origin,
    bool includeCompleted = false,
    DateTime? startTime,
  }) {
    final start = _roundUpToHalfHour(startTime ?? DateTime.now());

    final candidates = tasks.where((t) => includeCompleted || !t.isDone).toList();

    final located = candidates.where((t) => t.hasLocation).toList()
      ..sort((a, b) {
        final p = b.priority.compareTo(a.priority);
        if (p != 0) return p;
        return a.durationMinutes.compareTo(b.durationMinutes);
      });

    final withoutLocation = candidates.where((t) => !t.hasLocation).toList()
      ..sort((a, b) => b.priority.compareTo(a.priority));

    // ۱) گروه‌بندی بر اساس نزدیکی به مرکز هر گروه.
    final buckets = <_Bucket>[];
    for (final task in located) {
      _Bucket? best;
      var bestDistance = double.infinity;
      for (final bucket in buckets) {
        final d = haversineKm(bucket.centroid, task.geo!);
        if (d <= clusterRadiusKm && d < bestDistance) {
          best = bucket;
          bestDistance = d;
        }
      }
      if (best == null) {
        buckets.add(_Bucket()..add(task));
      } else {
        best.add(task);
      }
    }

    // ۲) ساخت مسیر برای هر گروه.
    final clusters = buckets
        .map((bucket) => _buildCluster(bucket.tasks, origin))
        .toList()
      ..sort((a, b) {
        final pa = _maxPriority(a);
        final pb = _maxPriority(b);
        final p = pb.compareTo(pa);
        if (p != 0) return p;
        final g = (b.isGrouped ? 1 : 0).compareTo(a.isGrouped ? 1 : 0);
        if (g != 0) return g;
        return b.savedMinutes.compareTo(a.savedMinutes);
      });

    var savedKm = 0.0;
    var savedMinutes = 0;
    var totalDistance = 0.0;
    var totalMinutes = 0;
    var groupedTasks = 0;
    var tripsSaved = 0;

    for (final c in clusters) {
      savedKm += c.savedKm;
      savedMinutes += c.savedMinutes;
      totalDistance += c.routeDistanceKm;
      totalMinutes += c.totalMinutes;
      if (c.isGrouped) {
        groupedTasks += c.stopCount;
        tripsSaved += c.stopCount - 1;
      }
    }

    return DailyPlan(
      clusters: clusters,
      withoutLocation: withoutLocation,
      savedKm: savedKm,
      savedMinutes: savedMinutes,
      totalDistanceKm: totalDistance,
      totalMinutes: totalMinutes,
      totalTasks: located.length + withoutLocation.length,
      startTime: start,
      groupedTasks: groupedTasks,
      groupedTripsSaved: tripsSaved,
    );
  }

  static int _maxPriority(TaskCluster cluster) {
    var best = 0;
    for (final stop in cluster.stops) {
      if (stop.task.priority > best) best = stop.task.priority;
    }
    return best;
  }

  static TaskCluster _buildCluster(List<Task> tasks, GeoPoint origin) {
    // انتخاب ایستگاه اول: بالاترین اولویت، در صورت تساوی نزدیک‌تر به مبدا.
    final remaining = List<Task>.from(tasks)
      ..sort((a, b) {
        final p = b.priority.compareTo(a.priority);
        if (p != 0) return p;
        return haversineKm(origin, a.geo!)
            .compareTo(haversineKm(origin, b.geo!));
      });

    final ordered = <Task>[remaining.removeAt(0)];

    // ترتیب بقیه: نزدیک‌ترین همسایه با کمی وزن برای اولویت بالاتر.
    while (remaining.isNotEmpty) {
      final current = ordered.last.geo!;
      var bestIndex = 0;
      var bestScore = double.infinity;
      for (var i = 0; i < remaining.length; i++) {
        final t = remaining[i];
        final weight = t.priority == Task.priorityHigh
            ? 0.85
            : (t.priority == Task.priorityLow ? 1.15 : 1.0);
        final score = haversineKm(current, t.geo!) * weight;
        if (score < bestScore) {
          bestScore = score;
          bestIndex = i;
        }
      }
      ordered.add(remaining.removeAt(bestIndex));
    }

    final stops = <PlanStop>[];
    var prev = origin;
    var elapsed = 0;
    var forwardKm = 0.0;
    var travelMinutes = 0;
    var tasksMinutes = 0;
    var baselineKm = 0.0;
    var baselineMinutes = 0;
    var latSum = 0.0;
    var lngSum = 0.0;

    for (var i = 0; i < ordered.length; i++) {
      final task = ordered[i];
      final geo = task.geo!;
      final d = haversineKm(prev, geo);
      final m = travelMinutesFor(d);
      elapsed += m;

      forwardKm += d;
      travelMinutes += m;
      tasksMinutes += task.durationMinutes;
      latSum += geo.lat;
      lngSum += geo.lng;

      // حالت بدون گروه‌بندی: برای هر کار یک رفت‌وبرگشت جدا از مبدا.
      final singleRoundTrip = 2 * haversineKm(origin, geo);
      baselineKm += singleRoundTrip;
      baselineMinutes += travelMinutesFor(singleRoundTrip);

      stops.add(PlanStop(
        task: task,
        order: i + 1,
        distanceFromPrevKm: d,
        travelMinutesFromPrev: m,
        arrivalOffsetMinutes: elapsed,
      ));
      elapsed += task.durationMinutes + stopOverheadMinutes;
      prev = geo;
    }

    // برگشت به مبدا در پایان مسیر.
    final returnKm = haversineKm(prev, origin);
    final returnMinutes = travelMinutesFor(returnKm);
    final routeKm = forwardKm + returnKm;
    final totalTravel = travelMinutes + returnMinutes;

    final savedKm = math.max(0.0, baselineKm - routeKm);
    final savedMinutes = math.max(0, baselineMinutes - totalTravel);

    return TaskCluster(
      stops: stops,
      routeDistanceKm: routeKm,
      travelMinutes: totalTravel,
      tasksMinutes: tasksMinutes,
      baselineDistanceKm: baselineKm,
      savedKm: savedKm,
      savedMinutes: savedMinutes,
      centroid: GeoPoint(
        lat: latSum / ordered.length,
        lng: lngSum / ordered.length,
      ),
    );
  }

  static DateTime _roundUpToHalfHour(DateTime now) {
    final base = DateTime(now.year, now.month, now.day, now.hour);
    if (now.minute == 0) return base;
    if (now.minute <= 30) return base.add(const Duration(minutes: 30));
    return base.add(const Duration(hours: 1));
  }
}

class _Bucket {
  final List<Task> tasks = [];
  double _latSum = 0;
  double _lngSum = 0;

  void add(Task task) {
    tasks.add(task);
    _latSum += task.lat!;
    _lngSum += task.lng!;
  }

  GeoPoint get centroid => GeoPoint(
        lat: _latSum / tasks.length,
        lng: _lngSum / tasks.length,
      );
}
