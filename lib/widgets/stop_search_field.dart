import 'package:material_ui/material_ui.dart';

import '../models/stop.dart';
import '../services/supabase_service.dart';

class StopSearchField extends StatefulWidget {
  final String label;
  final IconData icon;
  final ValueChanged<Stop?> onSelected;

  const StopSearchField({
    super.key,
    required this.label,
    required this.icon,
    required this.onSelected,
  });

  @override
  State<StopSearchField> createState() => _StopSearchFieldState();
}

class _StopSearchFieldState extends State<StopSearchField> {
  final service = SupabaseService();
  final controller = TextEditingController();

  List<Stop> results = [];
  Stop? selectedStop;

  bool loading = false;
  String? error;
  int requestId = 0;

  static const primary = Color(0xFF123B59);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> search(String value) async {
    final id = ++requestId;

    widget.onSelected(null);

    setState(() {
      selectedStop = null;
      results = [];
      error = null;
      loading = value.trim().length >= 2;
    });

    if (value.trim().length < 2) return;

    await Future.delayed(const Duration(milliseconds: 350));

    if (!mounted || id != requestId) return;

    try {
      final stops = await service.searchStops(value);

      if (!mounted || id != requestId) return;

      setState(() {
        results = stops;
        loading = false;
      });
    } catch (e) {
      if (!mounted || id != requestId) return;

      setState(() {
        loading = false;
        error = 'Não foi possível pesquisar as paragens.';
      });
    }
  }

  void selectStop(Stop stop) {
    requestId++;

    controller.text = stop.name;

    setState(() {
      selectedStop = stop;
      results = [];
      loading = false;
      error = null;
    });

    widget.onSelected(stop);

    FocusScope.of(context).unfocus();
  }

  Color accessibilityColor(Stop stop) {
    switch (stop.wheelchairBoarding) {
      case 1:
        return const Color(0xFF166534);
      case 2:
        return const Color(0xFFB91C1C);
      default:
        return const Color(0xFF475569);
    }
  }

  IconData accessibilityIcon(Stop stop) {
    switch (stop.wheelchairBoarding) {
      case 1:
        return Icons.accessible;
      case 2:
        return Icons.cancel_outlined;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: primary,
          ),
        ),

        const SizedBox(height: 10),

        TextFormField(
          controller: controller,
          onChanged: search,
          style: const TextStyle(fontSize: 20),
          validator: (_) {
            if (selectedStop == null) {
              return 'Selecione uma paragem.';
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: 'Pesquisar paragem',
            prefixIcon: Icon(widget.icon, size: 28, color: primary),
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
                    tooltip: 'Limpar pesquisa',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      controller.clear();
                      search('');
                    },
                  )
                : null,
            contentPadding: const EdgeInsets.all(20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),

        if (loading)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'A pesquisar paragens',
              ),
            ),
          ),

        if (error != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              error!,
              style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 16),
            ),
          ),

        if (!loading &&
            error == null &&
            selectedStop == null &&
            controller.text.trim().length >= 2 &&
            results.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Não foram encontradas paragens.',
              style: TextStyle(fontSize: 17),
            ),
          ),

        if (selectedStop != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              selectedStop!.accessibilityText,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: accessibilityColor(selectedStop!),
              ),
            ),
          ),

        if (results.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 10),
            constraints: const BoxConstraints(maxHeight: 320),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFCBD5E1)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              primary: false,
              padding: EdgeInsets.zero,
              itemCount: results.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final stop = results[index];

                return ListTile(
                  minVerticalPadding: 16,
                  contentPadding: const EdgeInsets.all(14),
                  leading: const Icon(
                    Icons.location_on_outlined,
                    color: primary,
                    size: 30,
                  ),
                  title: Text(
                    stop.name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (stop.municipality.isNotEmpty)
                        Text(
                          stop.municipality,
                          style: const TextStyle(fontSize: 16),
                        ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Icon(
                            accessibilityIcon(stop),
                            color: accessibilityColor(stop),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              stop.accessibilityText,
                              style: TextStyle(
                                fontSize: 15,
                                color: accessibilityColor(stop),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  onTap: () => selectStop(stop),
                );
              },
            ),
          ),
      ],
    );
  }
}
