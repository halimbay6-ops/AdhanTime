import 'package:adhantime/app.dart';
import 'package:adhantime/services/dua_scheduler.dart';
import 'package:adhantime/services/settings_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AdhanTime smoke', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsStore(prefs)..load()),
          Provider(create: (_) => DuaScheduler(prefs)),
        ],
        child: const AdhanApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  });
}
