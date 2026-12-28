import 'package:material_ui/material_ui.dart';
import 'constants/colors.dart';
import 'screens/onboarding/splash_screen.dart';

void main() => runApp(const AgriHubApp());

class AgriHubApp extends StatelessWidget {
  const AgriHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriHub Nepal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.farmerBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.farmerGreen,
          primary: AppColors.farmerGreen,
          surface: AppColors.farmerBackground,
          onSurface: AppColors.textPrimary,
        ),
        useMaterial3: true,
        fontFamily: 'Lato',
      ),
      home: const SplashScreen(),
    );
  }
}
