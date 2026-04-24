import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'qibla_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    const pages = [HomeScreen(), QiblaScreen()];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: _NavBar(
        index: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final lang = Localizations.localeOf(context).languageCode;
    final isRtl = lang == 'ar';

    final items = [
      _Item(icon: Icons.home_rounded, label: _lbl('home', lang)),
      _Item(icon: Icons.explore_rounded, label: _lbl('qibla', lang)),
    ];

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0B1220).withValues(alpha: 0.96),
          border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(
                items.length,
                (i) => _NavItem(
                  item: items[i],
                  selected: index == i,
                  accent: accent,
                  onTap: () => onTap(i),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _lbl(String key, String lang) {
    const m = {
      'ar': {'home': 'الرئيسية', 'qibla': 'القبلة'},
      'en': {'home': 'Home', 'qibla': 'Qibla'},
      'fr': {'home': 'Accueil', 'qibla': 'Qibla'},
    };
    return m[lang]?[key] ?? m['ar']![key]!;
  }
}

class _Item {
  const _Item({required this.icon, required this.label});
  final IconData icon;
  final String label;
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final _Item item;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = selected ? accent : Colors.white54;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.icon, color: c, size: 28),
            const SizedBox(height: 2),
            Text(
              item.label,
              style: TextStyle(
                color: c,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
