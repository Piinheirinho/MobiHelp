import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../models/stop.dart';
import '../services/supabase_service.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/stop_search_field.dart';
import '../widgets/journey_map.dart';

import 'journey_results_screen.dart';

class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key});

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen> {
  static const primary = Color(0xFF123B59);

  final formKey = GlobalKey<FormState>();
  final mapController = MapController();
  final service = SupabaseService();

  Stop? origem;
  Stop? destino;

  bool viagemAcessivel = true;
  bool bicicleta = false;
  bool locating = false;

  String horario = 'now';

  DateTime dataViagem = DateTime(2025, 11, 13);

  TimeOfDay horaViagem = const TimeOfDay(hour: 8, minute: 0);

  @override
  void dispose() {
    mapController.dispose();
    super.dispose();
  }

  void mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem, style: const TextStyle(fontSize: 17))),
    );
  }

  void selecionarOrigem(Stop? stop) {
    setState(() {
      origem = stop;
    });
  }

  void selecionarDestino(Stop? stop) {
    setState(() {
      destino = stop;
    });
  }

  void trocarParagens() {
    FocusScope.of(context).unfocus();

    setState(() {
      final anterior = origem;
      origem = destino;
      destino = anterior;
    });
  }

  Future<void> escolherData() async {
    final date = await showDatePicker(
      context: context,
      initialDate: dataViagem,
      firstDate: DateTime(2025, 3, 31),
      lastDate: DateTime(2025, 12, 31),
      helpText: 'Escolher data da viagem',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
    );

    if (date != null && mounted) {
      setState(() {
        dataViagem = date;
      });
    }
  }

  Future<void> escolherHora() async {
    final time = await showTimePicker(
      context: context,
      initialTime: horaViagem,
      helpText: 'Escolher hora da viagem',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (time != null && mounted) {
      setState(() {
        horaViagem = time;
      });
    }
  }

  String formatarData(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');

    return '$d/$m/${date.year}';
  }

  String formatarHora(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');

    return '$h:$m';
  }

  Future<void> utilizarLocalizacao() async {
    if (locating) return;

    setState(() {
      locating = true;
    });

    try {
      final enabled = await Geolocator.isLocationServiceEnabled();

      if (!enabled) {
        if (mounted) {
          mostrarMensagem('Ative a localização do dispositivo.');
        }
        return;
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          mostrarMensagem('Permissão de localização não concedida.');
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      if (!mounted) return;

      final latitude = position.latitude;
      final longitude = position.longitude;

      final nearby = await service.getMapStops(
        south: latitude - 0.02,
        north: latitude + 0.02,
        west: longitude - 0.03,
        east: longitude + 0.03,
      );

      if (!mounted) return;

      Stop? closest;
      double closestDistance = double.infinity;

      for (final stop in nearby) {
        if (stop.latitude == null || stop.longitude == null) {
          continue;
        }

        final distance = Geolocator.distanceBetween(
          latitude,
          longitude,
          stop.latitude!,
          stop.longitude!,
        );

        if (distance < closestDistance) {
          closestDistance = distance;
          closest = stop;
        }
      }

      if (closest == null || closestDistance > 2000) {
        mostrarMensagem(
          'Não foram encontradas paragens '
          'num raio de 2 km.',
        );
        return;
      }

      final selected = closest;

      final confirm = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Paragem mais próxima'),
            content: Text(
              '${selected.name}\n\n'
              'Distância em linha reta: '
              '${closestDistance.round()} metros.\n\n'
              '${selected.accessibilityText} (teste).\n\n'
              'Pretende utilizar esta paragem como origem?',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },
                child: const Text('Selecionar'),
              ),
            ],
          );
        },
      );

      if (!mounted || confirm != true) return;

      selecionarOrigem(selected);

      mapController.move(LatLng(selected.latitude!, selected.longitude!), 16);
    } catch (_) {
      if (mounted) {
        mostrarMensagem('Não foi possível obter a sua localização.');
      }
    } finally {
      if (mounted) {
        setState(() {
          locating = false;
        });
      }
    }
  }

  void procurarViagem() {
    if (!formKey.currentState!.validate()) return;

    if (origem == null || destino == null) {
      mostrarMensagem('Selecione a origem e o destino.');
      return;
    }

    if (origem!.id == destino!.id) {
      mostrarMensagem('A origem e o destino devem ser diferentes.');
      return;
    }

    FocusScope.of(context).unfocus();

    final dateTime = DateTime(
      dataViagem.year,
      dataViagem.month,
      dataViagem.day,
      horaViagem.hour,
      horaViagem.minute,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JourneyResultsScreen(
          origin: origem!,
          destination: destino!,
          accessibility: viagemAcessivel ? 'only' : 'all',
          bicycle: bicicleta,
          mode: horario,
          dateTime: dateTime,
        ),
      ),
    );
  }

  Widget preferencia({
    required String label,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 28, color: primary),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ),

          SegmentedButton<bool>(
            segments: const [
              ButtonSegment<bool>(value: true, label: Text('Sim')),
              ButtonSegment<bool>(value: false, label: Text('Não')),
            ],
            selected: {value},
            showSelectedIcon: false,
            onSelectionChanged: (selection) {
              onChanged(selection.first);
            },
            style: ButtonStyle(
              minimumSize: const WidgetStatePropertyAll(Size(55, 48)),
              backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
                return states.contains(WidgetState.selected)
                    ? primary
                    : Colors.white;
              }),
              foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
                return states.contains(WidgetState.selected)
                    ? Colors.white
                    : primary;
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget formulario() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      StopSearchField(
                        label: 'Local de partida',
                        icon: Icons.location_on_outlined,
                        selectedStop: origem,
                        onSelected: selecionarOrigem,
                      ),

                      const SizedBox(height: 16),

                      StopSearchField(
                        label: 'Destino',
                        icon: Icons.flag_outlined,
                        selectedStop: destino,
                        onSelected: selecionarDestino,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 6),

                IconButton(
                  tooltip: 'Trocar origem e destino',
                  onPressed: trocarParagens,
                  icon: const Icon(Icons.swap_vert, size: 32, color: primary),
                ),
              ],
            ),

            const SizedBox(height: 14),

            OutlinedButton.icon(
              onPressed: locating ? null : utilizarLocalizacao,

              icon: locating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),

              label: Text(
                locating
                    ? 'A obter localização...'
                    : 'Utilizar a minha localização',
                style: const TextStyle(fontSize: 16),
              ),

              style: OutlinedButton.styleFrom(
                foregroundColor: primary,
                minimumSize: const Size(0, 52),
              ),
            ),

            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: horario,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Horário da viagem',
                prefixIcon: const Icon(Icons.schedule, color: primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'now',
                  child: Text('Agora (demonstração)'),
                ),
                DropdownMenuItem(value: 'departure', child: Text('Partir às')),
                DropdownMenuItem(value: 'arrival', child: Text('Chegar às')),
              ],
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  horario = value;
                });
              },
            ),

            if (horario != 'now') ...[
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: escolherData,
                      icon: const Icon(Icons.calendar_month),
                      label: Text(formatarData(dataViagem)),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 50),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: escolherHora,
                      icon: const Icon(Icons.schedule),
                      label: Text(formatarHora(horaViagem)),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 50),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 10),
            const Divider(),

            preferencia(
              label: 'Viagem acessível',
              icon: Icons.accessible,
              value: viagemAcessivel,
              onChanged: (value) {
                setState(() {
                  viagemAcessivel = value;
                });
              },
            ),

            preferencia(
              label: 'Transportar bicicleta',
              icon: Icons.pedal_bike,
              value: bicicleta,
              onChanged: (value) {
                setState(() {
                  bicicleta = value;
                });
              },
            ),

            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: procurarViagem,
              icon: const Icon(Icons.search, size: 28),
              label: const Text(
                'Procurar viagem',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 60),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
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
        backgroundColor: primary,
        foregroundColor: Colors.white,
        toolbarHeight: 70,
        title: const Text(
          'Planear viagem',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final mapHeight = (constraints.maxHeight * 0.7)
                .clamp(450.0, 900.0)
                .toDouble();

            return SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3CD),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFF854D0E),
                        ),

                        SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            'Modo de demonstração: horários '
                            'de 2025 e acessibilidade fictícia.',
                            style: TextStyle(
                              color: Color(0xFF854D0E),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 750),
                      child: formulario(),
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'Mapa de paragens',
                    style: TextStyle(
                      color: primary,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Toque numa paragem para escolher '
                    'a partida ou o destino.',
                    style: TextStyle(fontSize: 16),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    height: mapHeight,
                    child: JourneyMap(
                      controller: mapController,
                      origin: origem,
                      destination: destino,
                      onOriginSelected: selecionarOrigem,
                      onDestinationSelected: selecionarDestino,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),

      bottomNavigationBar: const BottomNav(),
    );
  }
}
