import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/glass_card.dart';

class AzkarScreen extends StatefulWidget {
  const AzkarScreen({super.key});

  @override
  State<AzkarScreen> createState() => _AzkarScreenState();
}

class _AzkarScreenState extends State<AzkarScreen> {
  late Future<List<_AzkarSection>> _load;

  @override
  void initState() {
    super.initState();
    _load = _read();
  }

  Future<List<_AzkarSection>> _read() async {
    final raw = await rootBundle.loadString('assets/data/azkar.json');
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => _AzkarSection(
              title: e['title'] as String,
              items: (e['items'] as List<dynamic>).cast<String>(),
            ))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/mosque_bg.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: const Color(0xFF0B1220)),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withValues(alpha: 0.55),
                  Colors.black.withValues(alpha: 0.82),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: FutureBuilder<List<_AzkarSection>>(
              future: _load,
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final data = snap.data!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'الأذكار والأدعية',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        itemCount: data.length,
                        itemBuilder: (_, i) {
                          final sec = data[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: GlassCard(
                              padding: const EdgeInsets.all(12),
                              child: ExpansionTile(
                                tilePadding: EdgeInsets.zero,
                                iconColor: Colors.white70,
                                collapsedIconColor: Colors.white54,
                                title: Text(
                                  sec.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                children: [
                                  for (final line in sec.items)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: Text(
                                          line,
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: 0.92),
                                            height: 1.65,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AzkarSection {
  _AzkarSection({required this.title, required this.items});
  final String title;
  final List<String> items;
}
