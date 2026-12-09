import 'package:material_ui/material_ui.dart';

import '../models/stop.dart';
import '../services/supabase_service.dart';
import '../widgets/bottom_nav.dart';

class JourneyResultsScreen extends StatefulWidget {
  final Stop origin;
  final Stop destination;
  final bool accessible;

  const JourneyResultsScreen({
    super.key,
    required this.origin,
    required this.destination,
    required this.accessible,
  });

  @override
  State<JourneyResultsScreen> createState() => _JourneyResultsScreenState();
}

class _JourneyResultsScreenState extends State<JourneyResultsScreen> {
  static const primary = Color(0xFF123B59);

  final service = SupabaseService();

  late Future<List<Map<String, dynamic>>> journeys;

  @override
  void initState() {
    super.initState();
    journeys = loadJourneys();
  }

  Future<List<Map<String, dynamic>>> loadJourneys() {
    return service.searchJourneys(
      originId: widget.origin.id,
      destinationId: widget.destination.id,
      accessible: widget.accessible,
    );
  }

  void retry() {
    setState(() {
      journeys = loadJourneys();
    });
  }

  String formatTime(dynamic value, dynamic serviceDate) {
    final parts = value.toString().split(':');
    final date = DateTime.tryParse(serviceDate.toString());

    if (parts.length < 2 || date == null) {
      return value?.toString() ?? '--:--';
    }

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null || minute == null) {
      return value.toString();
    }

    final time = date.add(Duration(hours: hour, minutes: minute));

    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    final d = time.day.toString().padLeft(2, '0');
    final month = time.month.toString().padLeft(2, '0');

    return '$h:$m · $d/$month';
  }

  Widget accessibilityItem(String label, dynamic value) {
    final code = int.tryParse(value.toString()) ?? 0;

    final Color color;
    final IconData icon;
    final String text;

    if (code == 1) {
      color = const Color(0xFF166534);
      icon = Icons.check_circle_outline;
      text = 'Acessível';
    } else if (code == 2) {
      color = const Color(0xFFB91C1C);
      icon = Icons.cancel_outlined;
      text = 'Não acessível';
    } else {
      color = const Color(0xFF854D0E);
      icon = Icons.help_outline;
      text = 'Informação desconhecida';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 17)),
                Text(
                  text,
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget journeyCard(Map<String, dynamic> trip) {
    final status = trip['accessibility_status'];

    final Color statusColor;
    final String statusText;
    final IconData statusIcon;

    if (status == 'accessible') {
      statusColor = const Color(0xFF166534);
      statusText = 'Acessibilidade indicada';
      statusIcon = Icons.accessible;
    } else if (status == 'not_accessible') {
      statusColor = const Color(0xFFB91C1C);
      statusText = 'Viagem não acessível';
      statusIcon = Icons.cancel_outlined;
    } else {
      statusColor = const Color(0xFF854D0E);
      statusText = 'Acessibilidade não confirmada';
      statusIcon = Icons.help_outline;
    }

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    trip['route_short_name'] ?? trip['route_id'] ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Text(
                    'Autocarro direto',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              trip['route_long_name'] ?? '',
              style: const TextStyle(fontSize: 18),
            ),

            if (trip['trip_headsign'] != null)
              Text(
                'Direção: ${trip['trip_headsign']}',
                style: const TextStyle(fontSize: 16),
              ),

            const SizedBox(height: 20),

            Text(
              'Partida: ${formatTime(trip['departure_time'], trip['service_date'])}',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: primary,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Chegada: ${formatTime(trip['arrival_time'], trip['service_date'])}',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: primary,
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: statusColor),
              ),
              child: Row(
                children: [
                  Icon(statusIcon, color: statusColor, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            accessibilityItem(
              'Paragem de partida',
              trip['origin_accessibility'],
            ),

            accessibilityItem('Veículo', trip['vehicle_accessibility']),

            accessibilityItem(
              'Paragem de chegada',
              trip['destination_accessibility'],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: const Text('Viagens disponíveis'),
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: journeys,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 20),
                        Text(
                          'A procurar viagens...',
                          style: TextStyle(fontSize: 20),
                        ),
                      ],
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      const Text(
                        'Não foi possível procurar viagens.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 20),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: retry,
                        child: const Text('Tentar novamente'),
                      ),
                    ],
                  );
                }

                final data = snapshot.data ?? [];

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Text(
                      'A sua viagem',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: primary,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Partida: ${widget.origin.name}',
                      style: const TextStyle(fontSize: 20),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Destino: ${widget.destination.name}',
                      style: const TextStyle(fontSize: 20),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Horários previstos nas próximas 24 horas.',
                      style: TextStyle(fontSize: 17),
                    ),

                    const SizedBox(height: 8),

                    if (widget.accessible)
                      const Text(
                        'Viagens acessíveis apresentadas primeiro.',
                        style: TextStyle(fontSize: 17),
                      ),

                    const SizedBox(height: 20),

                    if (data.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text(
                            'Não foram encontradas viagens diretas '
                            'nas próximas 24 horas.',
                            style: TextStyle(fontSize: 20),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),

                    if (data.isNotEmpty)
                      Text(
                        '${data.length} resultados',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                    const SizedBox(height: 16),

                    ...data.map(journeyCard),

                    const Text(
                      'A informação de acessibilidade é baseada '
                      'nos dados disponibilizados pelos operadores. '
                      'Não inclui obstáculos nos percursos pedonais.',
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }
}
