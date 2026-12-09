import 'package:material_ui/material_ui.dart';

import '../widgets/bottom_nav.dart';

class StopsScreen extends StatelessWidget {
  const StopsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paragens próximas')),
      body: const Center(
        child: Text(
          'Pesquisa de paragens em desenvolvimento.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20),
        ),
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }
}
