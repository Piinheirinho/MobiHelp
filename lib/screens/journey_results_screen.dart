import 'package:material_ui/material_ui.dart';

import '../models/stop.dart';
import '../services/supabase_service.dart';
import '../widgets/bottom_nav.dart';

class JourneyResultsScreen extends StatefulWidget {
  final Stop origin;
  final Stop destination;
  final String accessibility;
  final bool bicycle;
  final String mode;
  final DateTime? dateTime;

  const JourneyResultsScreen({
    super.key,
    required this.origin,
    required this.destination,
    required this.accessibility,
    required this.bicycle,
    this.mode = 'now',
    this.dateTime,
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
      accessibility: widget.accessibility,
      bicycle: widget.bicycle,
      mode: widget.mode,
      dateTime: widget.dateTime,
    );
  }

  void retry() {
    setState(() {
      journeys = loadJourneys();
    });
  }

  DateTime? parseTime(dynamic value, dynamic date) {
    final parts = value.toString().split(':');
    final serviceDate = DateTime.tryParse(date.toString());

    if (parts.length < 2 || serviceDate == null) {
      return null;
    }

    final hours = int.tryParse(parts[0]);
    final minutes = int.tryParse(parts[1]);
    final seconds = parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0;

    if (hours == null || minutes == null) {
      return null;
    }

    return serviceDate.add(
      Duration(hours: hours, minutes: minutes, seconds: seconds),
    );
  }

  String formatTime(dynamic value, dynamic date) {
    final time = parseTime(value, date);

    if (time == null) {
      return '--:--';
    }

    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');

    return '$h:$m';
  }

  String formatDate(DateTime? date) {
    if (date == null) return '';

    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');

    return '$d/$m/${date.year}';
  }

  String durationText(Map<String, dynamic> trip) {
    final departure = parseTime(trip['departure_time'], trip['service_date']);

    final arrival = parseTime(trip['arrival_time'], trip['service_date']);

    if (departure == null || arrival == null) {
      return 'Duração desconhecida';
    }

    final duration = arrival.difference(departure);

    if (duration.isNegative) {
      return 'Duração desconhecida';
    }

    if (duration.inMinutes < 1) {
      return 'Menos de 1 minuto';
    }

    if (duration.inHours == 0) {
      return '${duration.inMinutes} min';
    }

    return '${duration.inHours} h '
        '${duration.inMinutes % 60} min';
  }

  Widget accessibilityItem({
    required String label,
    required dynamic value,
    required IconData itemIcon,
    bool bicycle = false,
  }) {
    final code = int.tryParse(value.toString()) ?? 0;

    final Color color;
    final String text;
    final IconData statusIcon;

    if (code == 1) {
      color = const Color(0xFF166534);
      text = bicycle ? 'Permitido' : 'Acessível';
      statusIcon = Icons.check_circle_outline;
    } else if (code == 2) {
      color = const Color(0xFFB91C1C);
      text = bicycle ? 'Não permitido' : 'Não acessível';
      statusIcon = Icons.cancel_outlined;
    } else {
      color = const Color(0xFF854D0E);
      text = 'Desconhecido';
      statusIcon = Icons.help_outline;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(itemIcon, color: primary, size: 26),

          const SizedBox(width: 12),

          Expanded(child: Text(label, style: const TextStyle(fontSize: 17))),

          const SizedBox(width: 8),

          Icon(statusIcon, color: color, size: 23),

          const SizedBox(width: 6),

          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget timeColumn(String label, dynamic time, dynamic date) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 5),
        Text(
          formatTime(time, date),
          style: const TextStyle(
            color: primary,
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          formatDate(parseTime(time, date)),
          style: const TextStyle(fontSize: 14),
        ),
      ],
    );
  }

  Widget journeyCard(Map<String, dynamic> trip) {
    final status = trip['accessibility_status'];
    final fictional = trip['fictional_accessibility'] == true;

    final Color statusColor;
    final String statusText;
    final IconData statusIcon;

    if (status == 'accessible') {
      statusColor = const Color(0xFF166534);
      statusText = 'Viagem acessível';
      statusIcon = Icons.accessible;
    } else if (status == 'not_accessible') {
      statusColor = const Color(0xFFB91C1C);
      statusText = 'Viagem não acessível';
      statusIcon = Icons.cancel_outlined;
    } else {
      statusColor = const Color(0xFF854D0E);
      statusText = 'Acessibilidade desconhecida';
      statusIcon = Icons.help_outline;
    }

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    trip['route_short_name'] ?? trip['route_id'] ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Autocarro direto',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        trip['trip_headsign'] ?? '',
                        style: const TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: timeColumn(
                    'Partida',
                    trip['departure_time'],
                    trip['service_date'],
                  ),
                ),

                const Icon(Icons.arrow_forward, color: primary, size: 28),

                Expanded(
                  child: timeColumn(
                    'Chegada',
                    trip['arrival_time'],
                    trip['service_date'],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              durationText(trip),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.08),
                border: Border.all(color: statusColor),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(statusIcon, color: statusColor, size: 30),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      fictional ? '$statusText (teste)' : statusText,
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

            if (fictional)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  'Informação fictícia de acessibilidade '
                  'e transporte de bicicletas.',
                  style: TextStyle(color: Color(0xFF854D0E), fontSize: 14),
                ),
              ),

            const SizedBox(height: 12),

            accessibilityItem(
              label: 'Embarque',
              value: trip['origin_accessibility'],
              itemIcon: Icons.location_on_outlined,
            ),

            accessibilityItem(
              label: 'Veículo',
              value: trip['vehicle_accessibility'],
              itemIcon: Icons.directions_bus,
            ),

            accessibilityItem(
              label: 'Desembarque',
              value: trip['destination_accessibility'],
              itemIcon: Icons.flag_outlined,
            ),

            accessibilityItem(
              label: 'Bicicletas',
              value: trip['bikes_allowed'],
              itemIcon: Icons.pedal_bike,
              bicycle: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget emptyResults() {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.search_off, size: 55, color: primary),

            const SizedBox(height: 15),

            const Text(
              'Não foram encontradas viagens.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Text(
              widget.accessibility == 'only' || widget.bicycle
                  ? 'Não existem viagens diretas que '
                        'correspondam aos filtros selecionados.'
                  : 'Não existem viagens diretas entre '
                        'estas paragens no período pesquisado.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17),
            ),

            const SizedBox(height: 20),

            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text(
                'Alterar pesquisa',
                style: TextStyle(fontSize: 18),
              ),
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
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 50,
                            color: Colors.red,
                          ),

                          const SizedBox(height: 15),

                          const Text(
                            'Não foi possível procurar viagens.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 20),
                          ),

                          const SizedBox(height: 15),

                          ElevatedButton(
                            onPressed: retry,
                            child: const Text('Tentar novamente'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final data = snapshot.data ?? [];

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3CD),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Modo de demonstração: horários '
                        'históricos de 2025 e informação '
                        'fictícia de acessibilidade. '
                        'Não utilizar para viagens reais.',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF854D0E),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'A sua viagem',
                      style: TextStyle(
                        color: primary,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      'Partida: ${widget.origin.name}',
                      style: const TextStyle(fontSize: 19),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Destino: ${widget.destination.name}',
                      style: const TextStyle(fontSize: 19),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      '${data.length} viagens encontradas',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    if (data.isEmpty)
                      emptyResults()
                    else
                      ...data.map(journeyCard),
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
