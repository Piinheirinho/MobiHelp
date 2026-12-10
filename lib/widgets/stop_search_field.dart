import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/stop.dart';
import '../services/supabase_service.dart';

class StopSearchField extends StatefulWidget {
  final String label;
  final IconData icon;
  final Stop? selectedStop;
  final ValueChanged<Stop?> onSelected;

  const StopSearchField({
    super.key,
    required this.label,
    required this.icon,
    required this.onSelected,
    this.selectedStop,
  });

  @override
  State<StopSearchField> createState() => _StopSearchFieldState();
}

class _StopSearchFieldState extends State<StopSearchField> {
  static const primary = Color(0xFF123B59);

  final service = SupabaseService();
  final controller = TextEditingController();

  List<Stop> results = [];

  Stop? selectedStop;
  Timer? debounce;

  bool loading = false;
  String? error;

  int requestId = 0;

  @override
  void initState() {
    super.initState();

    selectedStop = widget.selectedStop;
    controller.text = selectedStop?.name ?? '';
  }

  @override
  void didUpdateWidget(covariant StopSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.selectedStop?.id != oldWidget.selectedStop?.id &&
        widget.selectedStop?.id != selectedStop?.id) {
      debounce?.cancel();
      requestId++;

      selectedStop = widget.selectedStop;
      controller.text = selectedStop?.name ?? '';

      results = [];
      loading = false;
      error = null;
    }
  }

  @override
  void dispose() {
    debounce?.cancel();
    controller.dispose();
    super.dispose();
  }

  void search(String value) {
    debounce?.cancel();

    final id = ++requestId;
    final text = value.trim();

    setState(() {
      selectedStop = null;
      results = [];
      error = null;
      loading = text.length >= 2;
    });

    widget.onSelected(null);

    if (text.length < 2) return;

    debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final data = await service.searchStops(text);

        if (!mounted || id != requestId) return;

        setState(() {
          results = data;
          loading = false;
        });
      } catch (_) {
        if (!mounted || id != requestId) return;

        setState(() {
          loading = false;
          error = 'Não foi possível procurar paragens.';
        });
      }
    });
  }

  void selectStop(Stop stop) {
    debounce?.cancel();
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: primary,
          ),
        ),

        const SizedBox(height: 8),

        TextFormField(
          controller: controller,
          onChanged: search,
          style: const TextStyle(fontSize: 17),
          validator: (_) {
            if (selectedStop == null) {
              return 'Selecione uma paragem.';
            }

            return null;
          },
          decoration: InputDecoration(
            hintText: widget.label,
            prefixIcon: Icon(widget.icon, color: primary),
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
                    tooltip: 'Limpar campo',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      controller.clear();
                      search('');
                    },
                  )
                : null,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),

        if (loading)
          const Padding(
            padding: EdgeInsets.all(10),
            child: LinearProgressIndicator(),
          ),

        if (error != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(error!, style: const TextStyle(color: Colors.red)),
          ),

        if (!loading &&
            error == null &&
            selectedStop == null &&
            controller.text.trim().length >= 2 &&
            results.isEmpty)
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('Nenhuma paragem encontrada.'),
          ),

        if (results.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 8),
            constraints: const BoxConstraints(maxHeight: 250),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFCBD5E1)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              primary: false,
              itemCount: results.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final stop = results[index];

                return ListTile(
                  leading: const Icon(Icons.directions_bus, color: primary),
                  title: Text(stop.name, style: const TextStyle(fontSize: 17)),
                  subtitle: Text('${stop.accessibilityText} (teste)'),
                  onTap: () => selectStop(stop),
                );
              },
            ),
          ),
      ],
    );
  }
}
