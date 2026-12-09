import 'package:material_ui/material_ui.dart';

import 'journey_results_screen.dart';

import '../models/stop.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/stop_search_field.dart';

class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key});

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen> {
  static const primary = Color(0xFF123B59);

  final formKey = GlobalKey<FormState>();

  Stop? origem;
  Stop? destino;

  bool viagemAcessivel = true;

  void mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem, style: const TextStyle(fontSize: 17))),
    );
  }

  void procurarViagem() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    if (origem == null || destino == null) {
      mostrarMensagem('Selecione a origem e o destino.');
      return;
    }

    if (origem!.id == destino!.id) {
      mostrarMensagem('A origem e o destino devem ser diferentes.');
      return;
    }

    FocusScope.of(context).unfocus();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JourneyResultsScreen(
          origin: origem!,
          destination: destino!,
          accessible: viagemAcessivel,
        ),
      ),
    );
  }

  void voltarInicio() {
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),

      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        toolbarHeight: 75,
        leading: IconButton(
          tooltip: 'Regressar ao início',
          icon: const Icon(Icons.arrow_back, size: 30),
          onPressed: voltarInicio,
        ),
        title: const Text(
          'Planear viagem',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Onde vamos hoje?',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: primary,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Indique o local de partida e o destino.',
                  style: TextStyle(fontSize: 19, color: Color(0xFF475569)),
                ),

                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),

                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,

                      children: [
                        StopSearchField(
                          label: 'Local de partida',
                          icon: Icons.location_on_outlined,
                          onSelected: (stop) {
                            setState(() {
                              origem = stop;
                            });
                          },
                        ),

                        const SizedBox(height: 14),

                        OutlinedButton.icon(
                          onPressed: () {
                            mostrarMensagem(
                              'A localização GPS ainda está em desenvolvimento.',
                            );
                          },

                          icon: const Icon(Icons.my_location, size: 25),

                          label: const Text(
                            'Utilizar a minha localização',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 17),
                          ),

                          style: OutlinedButton.styleFrom(
                            foregroundColor: primary,
                            backgroundColor: const Color(0xFFE5EEF5),
                            minimumSize: const Size(0, 60),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),
                        const Divider(),
                        const SizedBox(height: 18),

                        StopSearchField(
                          label: 'Destino',
                          icon: Icons.flag_outlined,
                          onSelected: (stop) {
                            setState(() {
                              destino = stop;
                            });
                          },
                        ),

                        const SizedBox(height: 18),
                        const Divider(),

                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,

                          secondary: const Icon(
                            Icons.accessible,
                            color: primary,
                            size: 32,
                          ),

                          title: const Text(
                            'Privilegiar acessibilidade',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          subtitle: const Text(
                            'Dar prioridade a transportes acessíveis.',
                            style: TextStyle(fontSize: 15),
                          ),

                          value: viagemAcessivel,

                          onChanged: (value) {
                            setState(() {
                              viagemAcessivel = value;
                            });
                          },
                        ),

                        const SizedBox(height: 20),

                        ElevatedButton.icon(
                          onPressed: procurarViagem,

                          icon: const Icon(Icons.search, size: 28),

                          label: const Text(
                            'Procurar viagem',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 68),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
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
      ),

      bottomNavigationBar: const BottomNav(),
    );
  }
}
