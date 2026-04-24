import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../services/quran_page_service.dart';
import '../services/settings_store.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  final _svc = QuranPageService();
  final _ctrl = PageController();
  int _page = 1;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<SettingsStore>();
    final s = store.settings;

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1C1208), Color(0xFF2E1E0E)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        SafeArea(
          child: Column(
            children: [
              // ── Header ──
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C1A0A).withValues(alpha: 0.8),
                  border: Border(bottom: BorderSide(color: const Color(0xFFD4A84B).withValues(alpha: 0.3))),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        if (_page > 1) {
                          _ctrl.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                        }
                      },
                      icon: const Icon(Icons.navigate_before, color: Color(0xFFD4A84B)),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            s.tr('mushaf_title'),
                            style: GoogleFonts.amiri(
                              color: const Color(0xFFD4A84B),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            s.tr('warsh_label'),
                            style: TextStyle(color: const Color(0xFFD4A84B).withValues(alpha: 0.7), fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        if (_page < 604) {
                          _ctrl.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                        }
                      },
                      icon: const Icon(Icons.navigate_next, color: Color(0xFFD4A84B)),
                    ),
                  ],
                ),
              ),

              // ── Page View ──
              Expanded(
                child: PageView.builder(
                  controller: _ctrl,
                  itemCount: 604,
                  onPageChanged: (i) => setState(() => _page = i + 1),
                  itemBuilder: (context, i) {
                    final num = i + 1;
                    return FutureBuilder<List<QuranAyah>>(
                      future: _svc.loadPage(num),
                      builder: (context, snap) {
                        if (snap.hasError) {
                          return _PageError(error: snap.error.toString());
                        }
                        if (!snap.hasData) return const _PageLoading();
                        return _MushafPage(pageNum: num, ayahs: snap.data!);
                      },
                    );
                  },
                ),
              ),

              // ── Page nav ──
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                color: const Color(0xFF2C1A0A).withValues(alpha: 0.8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('$_page / 604',
                        style: const TextStyle(color: Color(0xFFD4A84B), fontWeight: FontWeight.bold)),
                    _PageJumper(
                      page: _page,
                      onJump: (p) => _ctrl.animateToPage(
                        p - 1,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MushafPage extends StatelessWidget {
  const _MushafPage({required this.pageNum, required this.ayahs});

  final int pageNum;
  final List<QuranAyah> ayahs;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF7EDCD),
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.55), blurRadius: 30, offset: const Offset(0, 14)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Decorative corner ornaments
              Positioned(top: 4, right: 4, child: _OrnamentCorner(angle: 0)),
              Positioned(top: 4, left: 4, child: _OrnamentCorner(angle: 270)),
              Positioned(bottom: 4, right: 4, child: _OrnamentCorner(angle: 90)),
              Positioned(bottom: 4, left: 4, child: _OrnamentCorner(angle: 180)),

              // Inner golden border
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFB8965A).withValues(alpha: 0.6)),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 36),
                child: Column(
                  children: [
                    // Page body
                    Expanded(
                      child: SingleChildScrollView(
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text.rich(
                            TextSpan(
                              children: [
                                for (final a in ayahs) ...[
                                  TextSpan(
                                    text: a.text,
                                    style: GoogleFonts.amiri(
                                      fontSize: 22,
                                      height: 2.2,
                                      color: const Color(0xFF1A0A00),
                                    ),
                                  ),
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 3),
                                      width: 26,
                                      height: 26,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Color(0xFF8B5A2B),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${a.numberInSurah}',
                                          style: const TextStyle(color: Color(0xFFF7EDCD), fontSize: 9.5),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const TextSpan(text: ' '),
                                ],
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                    // Ornamental divider
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          const Expanded(child: Divider(color: Color(0xFFB8965A), height: 1)),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(Icons.star_border, size: 14, color: Color(0xFFB8965A)),
                          ),
                          const Expanded(child: Divider(color: Color(0xFFB8965A), height: 1)),
                        ],
                      ),
                    ),
                    // Page number
                    Text(
                      '$pageNum',
                      style: const TextStyle(
                        color: Color(0xFF5D3A1A),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrnamentCorner extends StatelessWidget {
  const _OrnamentCorner({required this.angle});
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle * 3.14159 / 180,
      child: const Icon(Icons.brightness_low, size: 20, color: Color(0xFFB8965A)),
    );
  }
}

class _PageLoading extends StatelessWidget {
  const _PageLoading();

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.all(16),
        color: const Color(0xFFF7EDCD),
        child: const Center(child: CircularProgressIndicator(color: Color(0xFF8B5A2B))),
      );
}

class _PageError extends StatelessWidget {
  const _PageError({required this.error});
  final String error;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'تحقق من الاتصال بالإنترنت\n$error',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
        ),
      );
}

class _PageJumper extends StatelessWidget {
  const _PageJumper({required this.page, required this.onJump});

  final int page;
  final ValueChanged<int> onJump;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final ctrl = TextEditingController(text: '$page');
        final result = await showDialog<int>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('انتقال إلى صفحة'),
            content: TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              autofocus: true,
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              TextButton(
                onPressed: () {
                  final n = int.tryParse(ctrl.text.trim());
                  if (n != null && n >= 1 && n <= 604) Navigator.pop(ctx, n);
                },
                child: const Text('انتقال'),
              ),
            ],
          ),
        );
        if (result != null) onJump(result);
      },
      child: const Row(
        children: [
          Icon(Icons.search, color: Color(0xFFD4A84B), size: 18),
          SizedBox(width: 4),
          Text('انتقال', style: TextStyle(color: Color(0xFFD4A84B), fontSize: 13)),
        ],
      ),
    );
  }
}
