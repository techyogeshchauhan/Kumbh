import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class MapPin {
  const MapPin(
    this.point,
    this.label,
    this.icon,
    this.color, {
    this.tap,
    this.count,
  });
  final LatLng point;
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? tap;
  final int? count;
}

class PilotMap extends StatefulWidget {
  const PilotMap({
    super.key,
    required this.pins,
    this.line = const [],
    this.focus,
    this.accuracy,
    this.radiusAt,
    this.cameraChanged,
    this.focusZoom = 16,
    this.fitRoute = false,
  });
  final List<MapPin> pins;
  final List<LatLng> line;
  final LatLng? focus, radiusAt;
  final double? accuracy;
  final double focusZoom;
  final bool fitRoute;
  final ValueChanged<MapCamera>? cameraChanged;
  @override
  State<PilotMap> createState() => _PilotMapState();
}

class _PilotMapState extends State<PilotMap> {
  final controller = MapController();
  bool ready = false;
  void locate() {
    if (!mounted || !ready) return;
    final points = widget.line;
    if (widget.fitRoute && points.toSet().length > 1) {
      controller.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(points),
          padding: const EdgeInsets.all(40),
          maxZoom: 18,
        ),
      );
    } else if (widget.focus != null) {
      controller.move(widget.focus!, widget.focusZoom);
    }
  }

  @override
  void didUpdateWidget(PilotMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focus != widget.focus ||
        (widget.fitRoute && !listEquals(widget.line, oldWidget.line))) {
      WidgetsBinding.instance.addPostFrameCallback((_) => locate());
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: widget.focus ?? const LatLng(29.955, 78.165),
        initialZoom: widget.focus == null ? 12 : widget.focusZoom,
        onMapReady: () {
          ready = true;
          locate();
          widget.cameraChanged?.call(controller.camera);
        },
        onPositionChanged: (camera, _) => widget.cameraChanged?.call(camera),
      ),
      children: [
        TileLayer(
          urlTemplate: const String.fromEnvironment(
            'KUMBH_TILE_URL',
            defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          ),
          userAgentPackageName: 'com.khoyapaya.khoya_paya',
          maxNativeZoom: 19,
        ),
        if (widget.accuracy != null && widget.radiusAt != null)
          CircleLayer(
            circles: [
              CircleMarker(
                point: widget.radiusAt!,
                radius: widget.accuracy!,
                useRadiusInMeter: true,
                color: Colors.blue.withValues(alpha: .17),
                borderColor: Colors.blue,
                borderStrokeWidth: 1,
              ),
            ],
          ),
        if (widget.line.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(
                points: widget.line,
                strokeWidth: 5,
                color: const Color(0xff0d5e78),
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            for (final pin in widget.pins)
              Marker(
                point: pin.point,
                width: 42,
                height: 42,
                child: Tooltip(
                  message: pin.label,
                  child: Semantics(
                    button: pin.tap != null,
                    label: pin.label,
                    child: GestureDetector(
                      onTap: pin.tap,
                      child: Center(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: pin.color,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(5),
                            child: pin.count == null
                                ? Icon(pin.icon, color: Colors.white, size: 19)
                                : Text(
                                    '${pin.count}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        Align(
          alignment: Alignment.bottomRight,
          child: Material(
            color: Colors.white,
            child: InkWell(
              onTap: () => launchUrl(
                Uri.parse('https://www.openstreetmap.org/copyright'),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                child: Text(
                  '© OpenStreetMap contributors',
                  style: TextStyle(color: Colors.black87, fontSize: 11),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
