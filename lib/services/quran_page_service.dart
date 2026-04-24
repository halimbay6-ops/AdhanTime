import 'dart:convert';

import 'package:http/http.dart' as http;

class QuranAyah {
  QuranAyah({required this.text, required this.surahName, required this.numberInSurah});

  final String text;
  final String surahName;
  final int numberInSurah;
}

class QuranPageService {
  final _cache = <int, List<QuranAyah>>{};

  Future<List<QuranAyah>> loadPage(int page) async {
    if (page < 1 || page > 604) return [];
    if (_cache.containsKey(page)) return _cache[page]!;
    final uri = Uri.parse('https://api.alquran.cloud/v1/page/$page/quran-uthmani');
    final res = await http.get(uri).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('تعذر تحميل الصفحة');
    }
    final map = jsonDecode(res.body) as Map<String, dynamic>;
    final data = map['data'] as Map<String, dynamic>;
    final ayahs = (data['ayahs'] as List<dynamic>).map((raw) {
      final m = raw as Map<String, dynamic>;
      final surah = m['surah'] as Map<String, dynamic>;
      return QuranAyah(
        text: m['text'] as String,
        surahName: surah['name'] as String,
        numberInSurah: m['numberInSurah'] as int,
      );
    }).toList();
    _cache[page] = ayahs;
    return ayahs;
  }
}
