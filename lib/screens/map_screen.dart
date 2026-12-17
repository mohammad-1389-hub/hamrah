import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/theme.dart';
import '../models/task.dart';
import '../services/planner_service.dart';
import '../state/app_scope.dart';
import '../utils/formatters.dart';
import 'location_picker_screen.dart';

/// صفحه نقشه: نمایش موقعیت کارها و ترتیب پیشنهادی مراجعه.
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  Future<void> _pickOrigin(BuildContext context) async {
    final state = AppScope.of(context);
    final picked = await Navigator.of(context).push<GeoPoint>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initial: state.origin,
          title: 'انتخاب مبدا حرکت',
        ),
      ),
    );
    if (picked != null) {
      await state.setOrigin(picked, label: 'موقعیت انتخاب‌شده روی نقشه');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final plan = PlannerService.buildPlan(
      tasks: state.tasks,
      origin: state.origin,
    );
    final clusters = plan.clusters;

    final originLatLng = LatLng(state.origin.lat, state.origin.lng);
    final center = clusters.isEmpty
        ? originLatLng
        : LatLng(clusters.first.centroid.lat, clusters.first.centroid.lng);

    final polylines = <Polyline>[];
    final markers = <Marker>[
      Marker(
        point: originLatLng,
        width: 40,
        height: 40,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.navy, width: 2),
            boxShadow: softShadow,
          ),
          child: const Icon(Icons.home_rounded, size: 20, color: AppColors.navy),
        ),
      ),
    ];

    for (var i = 0; i < clusters.length; i++) {
      final cluster = clusters[i];
      final color = routePalette[i % routePalette.length];
      final points = <LatLng>[originLatLng];
      for (final stop in cluster.stops) {
        final task = stop.task;
        final point = LatLng(task.lat!, task.lng!);
        points.add(point);
        markers.add(
          Marker(
            point: point,
            width: 36,
            height: 36,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: softShadow,
              ),
              child: Text(
                toFa(stop.order),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        );
      }
      points.add(originLatLng);
      polylines.add(
        Polyline(
          points: points,
          strokeWidth: 3.5,
          color: color.withValues(alpha: 0.8),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'نقشه مسیرها',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'موقعیت کارها و ترتیب پیشنهادی مراجعه روی نقشه',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                  boxShadow: softShadow,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: AppColors.turquoiseSoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.home_work_rounded,
                        size: 19,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'مبدا حرکت',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${state.originLabel} • ${toFa(state.origin.toString())}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _pickOrigin(context),
                      child: const Text('تغییر'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      FlutterMap(
                        options: MapOptions(
                          initialCenter: center,
                          initialZoom: clusters.isEmpty ? 12 : 13.5,
                          minZoom: 4,
                          maxZoom: 19,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.hamrah.app',
                          ),
                          PolylineLayer(polylines: polylines),
                          MarkerLayer(markers: markers),
                        ],
                      ),
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            '© OpenStreetMap',
                            style: TextStyle(
                              fontSize: 9.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      if (clusters.isEmpty)
                        Center(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 24),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: softShadow,
                            ),
                            child: const Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_location_alt_outlined,
                                  size: 32,
                                  color: AppColors.turquoise,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'هنوز کاری با موقعیت مکانی ندارید',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'هنگام افزودن کار، موقعیت آن را روی نقشه انتخاب کنید تا اینجا نمایش داده شود.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    height: 1.7,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                  boxShadow: softShadow,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _MapStat(
                        label: 'مسیرها',
                        value: toFa(clusters.length),
                      ),
                    ),
                    Expanded(
                      child: _MapStat(
                        label: 'مسافت کل',
                        value: formatKm(plan.totalDistanceKm),
                      ),
                    ),
                    Expanded(
                      child: _MapStat(
                        label: 'صرفه‌جویی',
                        value: formatMinutes(plan.savedMinutes),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapStat extends StatelessWidget {
  final String label;
  final String value;

  const _MapStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
      ],
    );
  }
}
