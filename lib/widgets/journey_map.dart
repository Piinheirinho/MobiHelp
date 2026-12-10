import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/stop.dart';
import '../services/supabase_service.dart';

class JourneyMap extends StatefulWidget {
  final MapController controller;

  final Stop? origin;
  final Stop? destination;

  final ValueChanged<Stop> onOriginSelected;
  final ValueChanged<Stop> onDestinationSelected;

  const JourneyMap({
    super.key,
    required this.controller,
    required this.origin,
    required this.destination,
    required this.onOriginSelected,
    required this.onDestinationSelected,
  });

  @override
  State<JourneyMap> createState() => _JourneyMapState();
}

class _JourneyMapState extends State<JourneyMap> {
  static const primary = Color(0xFF123B59);

  final service = SupabaseService();

  List<Stop> stops = [];

  Timer? debounce;

  bool loading = false;
  bool zoomRequired = false;

  String? error;

  int requestId = 0;

  @override
  void dispose() {
    debounce?.cancel();
    super.dispose();
  }

  void scheduleLoad() {
    debounce?.cancel();

    debounce = Timer(const Duration(milliseconds: 400), loadStops);
  }

  Future<void> loadStops() async {
    if (!mounted) return;

    final id = ++requestId;
    final camera = widget.controller.camera;

    if (camera.zoom < 13) {
      setState(() {
        stops = [];
        zoomRequired = true;
        loading = false;
        error = null;
      });

      return;
    }

    final bounds = camera.visibleBounds;

    setState(() {
      loading = true;
      zoomRequired = false;
      error = null;
    });

    try {
      final data = await service.getMapStops(
        south: bounds.south,
        north: bounds.north,
        west: bounds.west,
        east: bounds.east,
      );

      if (!mounted || id != requestId) return;

      setState(() {
        stops = data;
        loading = false;
      });
    } catch (_) {
      if (!mounted || id != requestId) return;

      setState(() {
        loading = false;
        error = 'Não foi possível carregar as paragens.';
      });
    }
  }

  Color stopColor(Stop stop) {
    switch (stop.wheelchairBoarding) {
      case 1:
        return const Color(0xFF166534);
      case 2:
        return const Color(0xFFB91C1C);
      default:
        return const Color(0xFF64748B);
    }
  }

  IconData stopIcon(Stop stop) {
    switch (stop.wheelchairBoarding) {
      case 1:
        return Icons.accessible;
      case 2:
        return Icons.cancel_outlined;
      default:
        return Icons.help_outline;
    }
  }

  void showStop(Stop stop) {
    FocusScope.of(context).unfocus();

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.directions_bus, color: primary, size: 40),

                const SizedBox(height: 12),

                Text(
                  stop.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: primary,
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(stopIcon(stop), color: stopColor(stop), size: 28),

                    const SizedBox(width: 8),

                    Flexible(
                      child: Text(
                        '${stop.accessibilityText} (teste)',
                        style: TextStyle(color: stopColor(stop), fontSize: 17),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                const Text(
                  'Informação fictícia de acessibilidade.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14),
                ),

                const SizedBox(height: 24),

                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    widget.onOriginSelected(stop);
                  },
                  icon: const Icon(Icons.location_on),
                  label: const Text(
                    'Partir daqui',
                    style: TextStyle(fontSize: 19),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 60),
                  ),
                ),

                const SizedBox(height: 12),

                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    widget.onDestinationSelected(stop);
                  },
                  icon: const Icon(Icons.flag),
                  label: const Text(
                    'Chegar aqui',
                    style: TextStyle(fontSize: 19),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primary,
                    minimumSize: const Size(0, 60),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Marker buildMarker(Stop stop) {
    final isOrigin = stop.id == widget.origin?.id;
    final isDestination = stop.id == widget.destination?.id;

    final selected = isOrigin || isDestination;

    return Marker(
      point: LatLng(stop.latitude!, stop.longitude!),
      width: 48,
      height: 48,
      child: Semantics(
        button: true,
        label:
            '${stop.name}. '
            '${stop.accessibilityText}. Dados de teste.',
        child: GestureDetector(
          onTap: () => showStop(stop),
          child: Center(
            child: Container(
              width: selected ? 44 : 34,
              height: selected ? 44 : 34,
              decoration: BoxDecoration(
                color: selected ? primary : stopColor(stop),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: selected ? 3 : 2,
                ),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 4),
                ],
              ),
              child: Icon(
                isOrigin
                    ? Icons.location_on
                    : isDestination
                    ? Icons.flag
                    : stopIcon(stop),
                color: Colors.white,
                size: selected ? 27 : 21,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void zoom(double amount) {
    final camera = widget.controller.camera;

    widget.controller.move(
      camera.center,
      (camera.zoom + amount).clamp(10.0, 19.0).toDouble(),
    );

    scheduleLoad();
  }

  Widget legendItem(Color color, IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 19),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final allStops = <String, Stop>{
      for (final stop in stops) stop.id: stop,
      if (widget.origin != null) widget.origin!.id: widget.origin!,
      if (widget.destination != null)
        widget.destination!.id: widget.destination!,
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          FlutterMap(
            mapController: widget.controller,

            options: MapOptions(
              initialCenter: const LatLng(41.4078, -8.5198),
              initialZoom: 14,
              minZoom: 10,
              maxZoom: 19,

              onMapReady: scheduleLoad,

              onPositionChanged: (_, _) {
                scheduleLoad();
              },
            ),

            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.mobihelp',
                maxNativeZoom: 19,
              ),

              MarkerLayer(
                markers: allStops.values
                    .where(
                      (stop) => stop.latitude != null && stop.longitude != null,
                    )
                    .map(buildMarker)
                    .toList(),
              ),

              ExpandableAttributionLayer(
                alignment: Alignment.bottomRight,
                backgroundColor: Colors.white,
                foregroundColor: primary,
                adjacentPersistentChild: const Text(
                  '© OpenStreetMap contributors',
                  style: TextStyle(fontSize: 10),
                ),
                expandedBuilder: (context) => const Text(
                  'https://www.openstreetmap.org/copyright',
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ],
          ),

          Positioned(
            top: 12,
            left: 12,
            right: 65,
            child: Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Text(
                  zoomRequired
                      ? 'Aproxime o mapa para ver as paragens.'
                      : loading
                      ? 'A carregar paragens...'
                      : error ?? 'Toque numa paragem do mapa.',
                  style: const TextStyle(
                    fontSize: 14,
                    color: primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            top: 12,
            right: 12,
            child: Card(
              color: Colors.white,
              child: Column(
                children: [
                  IconButton(
                    tooltip: 'Aumentar zoom',
                    onPressed: () => zoom(1),
                    icon: const Icon(Icons.add),
                  ),

                  IconButton(
                    tooltip: 'Diminuir zoom',
                    onPressed: () => zoom(-1),
                    icon: const Icon(Icons.remove),
                  ),

                  IconButton(
                    tooltip: 'Centrar em Famalicão',
                    onPressed: () {
                      widget.controller.move(
                        const LatLng(41.4078, -8.5198),
                        14,
                      );
                      scheduleLoad();
                    },
                    icon: const Icon(Icons.center_focus_strong),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 30,
            left: 10,
            right: 10,
            child: Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    legendItem(
                      const Color(0xFF166534),
                      Icons.accessible,
                      'Acessível',
                    ),
                    legendItem(
                      const Color(0xFFB91C1C),
                      Icons.cancel_outlined,
                      'Não acessível',
                    ),
                    legendItem(
                      const Color(0xFF64748B),
                      Icons.help_outline,
                      'Desconhecida',
                    ),
                    const Text(
                      'Dados de teste',
                      style: TextStyle(fontSize: 12),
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
