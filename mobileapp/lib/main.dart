import 'package:material_ui/material_ui.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const AgriHubApp());
}

class AgriHubApp extends StatelessWidget {
  const AgriHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriHub Nepal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2D7A4F),
          primary: const Color(0xFF2D7A4F),
        ),
        useMaterial3: true,
        fontFamily: 'Inter',
      ),
      home: const SplashScreen(),
    );
  }
}
