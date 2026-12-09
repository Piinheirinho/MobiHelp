import 'package:material_ui/material_ui.dart';

import '../widgets/bottom_nav.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa de transportes')),
      body: const Center(
        child: Text('Mapa em desenvolvimento.', style: TextStyle(fontSize: 20)),
      ),
      bottomNavigationBar: const BottomNav(selectedIndex: 1),
    );
  }
}
