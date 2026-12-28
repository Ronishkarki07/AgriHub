import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/widgets/brand.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Timer timer;

  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(milliseconds: 1500), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            brandMark(64),
            const SizedBox(height: 8),
            Text('AgriHub', style: titleStyle(28, color: green)),
            const SizedBox(height: 8),
            Text(
              'Connecting Farmers with Consumers',
              style: body(size: 16, color: muted),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            const SizedBox.square(
              dimension: 32,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            const SizedBox(height: 8),
            Text('Loading AgriHub…', style: body(size: 12, color: muted)),
            const SizedBox(height: 48),
          ],
        ),
      ),
    ),
  );
}
