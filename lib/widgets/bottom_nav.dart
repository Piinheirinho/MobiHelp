import 'package:material_ui/material_ui.dart';

class BottomNav extends StatelessWidget {
  final int? selectedIndex;

  const BottomNav({super.key, this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            item(context, Icons.home_outlined, 'Início', '/', 0),
            item(context, Icons.map_outlined, 'Mapa', '/map', 1),
            item(context, Icons.favorite_border, 'Favoritos', '/favorites', 2),
            item(
              context,
              Icons.settings_outlined,
              'Definições',
              '/settings',
              3,
            ),
          ],
        ),
      ),
    );
  }

  Widget item(
    BuildContext context,
    IconData icon,
    String label,
    String route,
    int index,
  ) {
    final selected = selectedIndex == index;
    const primary = Color(0xFF123B59);

    return Expanded(
      child: Semantics(
        selected: selected,
        child: InkWell(
          onTap: () {
            if (selected) return;

            Navigator.pushNamedAndRemoveUntil(
              context,
              route,
              (current) => false,
            );
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 80),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
            color: selected ? const Color(0xFFE5EEF5) : Colors.white,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 30, color: primary),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: primary,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
