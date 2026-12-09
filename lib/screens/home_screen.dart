import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const primary = Color(0xFF123B59);
  static const background = Color(0xFFF4F7FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: primary,
        foregroundColor: Colors.white,
        toolbarHeight: 85,
        title: const Row(
          children: [
            Icon(Icons.accessibility_new, size: 38),
            SizedBox(width: 14),
            Text(
              'MobiHelp',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
          ],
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
                  'Escolha uma das opções abaixo.',
                  style: TextStyle(fontSize: 19, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 24),

                menuButton(
                  context,
                  icon: Icons.route,
                  title: 'Planear viagem',
                  description: 'Encontre as melhores viagens.',
                  route: '/journey',
                  highlighted: true,
                ),

                menuButton(
                  context,
                  icon: Icons.location_on_outlined,
                  title: 'Paragens próximas',
                  description: 'Encontre paragens perto de si.',
                  route: '/stops',
                ),

                menuButton(
                  context,
                  icon: Icons.directions_bus_outlined,
                  title: 'Linhas e horários',
                  description: 'Consulte os autocarros disponíveis.',
                  route: '/routes',
                ),

                menuButton(
                  context,
                  icon: Icons.map_outlined,
                  title: 'Mapa de transportes',
                  description: 'Encontre os autocarros no mapa.',
                  route: '/map',
                ),

                menuButton(
                  context,
                  icon: Icons.favorite_border,
                  title: 'Os meus favoritos',
                  description: 'Consulte as suas viagens favoritas.',
                  route: '/favorites',
                ),

                menuButton(
                  context,
                  icon: Icons.accessibility_new,
                  title: 'Configuração',
                  description: 'Personalize a sua aplicação.',
                  route: '/settings',
                ),

                const SizedBox(height: 16),
                const Text(
                  'MobiHelp · Mobilidade para todos',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Color(0xFF475569)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget menuButton(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required String route,
    bool highlighted = false,
  }) {
    final foreground = highlighted ? Colors.white : primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: highlighted ? primary : Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: highlighted ? primary : const Color(0xFFCBD5E1),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, route),
          child: Container(
            constraints: const BoxConstraints(minHeight: 105),
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: highlighted
                        ? const Color(0xFF29536F)
                        : const Color(0xFFE5EEF5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, size: 32, color: foreground),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: foreground,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 16,
                          color: highlighted
                              ? Colors.white
                              : const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: foreground, size: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
