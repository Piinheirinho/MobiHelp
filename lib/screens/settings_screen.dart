import 'package:material_ui/material_ui.dart';

import '../widgets/bottom_nav.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acessibilidade')),
      body: const Center(
        child: Text(
          'Definições de acessibilidade em desenvolvimento.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20),
        ),
      ),
      bottomNavigationBar: const BottomNav(selectedIndex: 3),
    );
  }
}
