import 'package:material_ui/material_ui.dart';

import '../widgets/bottom_nav.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Os meus favoritos')),
      body: const Center(
        child: Text(
          'Favoritos em desenvolvimento.',
          style: TextStyle(fontSize: 20),
        ),
      ),
      bottomNavigationBar: const BottomNav(selectedIndex: 2),
    );
  }
}
