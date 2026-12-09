import 'package:material_ui/material_ui.dart';
import 'screens/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BedrockSrApp());
}

class BedrockSrApp extends StatelessWidget {
  const BedrockSrApp({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF72E69A);
    return MaterialApp(
      title: 'BedrockSR',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101510),
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          brightness: Brightness.dark,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1B251D),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
          ),
        ),
      ),
      home: const AppShell(),
    );
  }
}
