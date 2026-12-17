import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/theme.dart';
import '../models/task.dart';
import '../utils/formatters.dart';

/// انتخاب موقعیت روی نقشه (OpenStreetMap). با لمس نقشه نشان جابه‌جا می‌شود.
class LocationPickerScreen extends StatefulWidget {
  final GeoPoint initial;
  final String title;

  const LocationPickerScreen({
    super.key,
    required this.initial,
    this.title = 'انتخاب موقعیت روی نقشه',
  });

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  late GeoPoint _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    final point = LatLng(_selected.lat, _selected.lng);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        leading: IconButton(
          tooltip: 'بازگشت',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: point,
              initialZoom: 15,
              minZoom: 4,
              maxZoom: 19,
              onTap: (tapPosition, latLng) {
                setState(() {
                  _selected = GeoPoint(
                    lat: latLng.latitude,
                    lng: latLng.longitude,
                  );
                });
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.hamrah.app',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: point,
                    width: 48,
                    height: 48,
                    child: const Icon(
                      Icons.location_on_rounded,
                      size: 46,
                      color: AppColors.turquoise,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: softShadow,
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.touch_app_rounded,
                    size: 18,
                    color: AppColors.turquoise,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'روی نقشه بزنید تا نشان به آن نقطه منتقل شود.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: softShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.place_rounded,
                          color: AppColors.turquoise,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'موقعیت انتخاب‌شده: ${toFa('${_selected.lat.toStringAsFixed(5)} , ${_selected.lng.toStringAsFixed(5)}')}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).pop(_selected),
                      icon: const Icon(Icons.check_rounded, size: 20),
                      label: const Text('تایید موقعیت'),
                    ),
                    const SizedBox(height: 8),
                    const Center(
                      child: Text(
                        'نقشه: OpenStreetMap',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
