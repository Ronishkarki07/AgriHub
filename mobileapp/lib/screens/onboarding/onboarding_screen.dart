import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/widgets/brand.dart';
import '../auth/role_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final height =
        MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).vertical;
    final scale = ((height - 300) / 584).clamp(.5, 1.0);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                SizedBox(height: 51 * scale),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    brandMark(40),
                    const SizedBox(width: 9),
                    Text('AgriHub', style: titleStyle(28, color: green)),
                  ],
                ),
                SizedBox(height: 48 * scale),
                Center(
                  child: SizedBox(
                    width: 342 * scale,
                    child: const HarvestArt(),
                  ),
                ),
                SizedBox(height: 27 * scale),
                Text(
                  'NEPAL',
                  textAlign: TextAlign.center,
                  style: body(
                    size: 12,
                    bold: true,
                    color: green,
                  ).copyWith(letterSpacing: 2),
                ),
                SizedBox(height: 18 * scale),
                Text(
                  'Fresh produce,\ndirect from farmers',
                  textAlign: TextAlign.center,
                  style: titleStyle(
                    MediaQuery.sizeOf(context).width < 360 ? 28 : 33,
                  ).copyWith(height: 39 / 33, letterSpacing: -.7),
                ),
                SizedBox(height: 26 * scale),
                Text(
                  'Buy fresh food from local farms or sell your harvest to customers across Nepal.',
                  textAlign: TextAlign.center,
                  style: body(size: 16, color: muted).copyWith(height: 25 / 16),
                ),
                SizedBox(height: 72 * scale),
                SizedBox(
                  height: 58,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RoleScreen()),
                    ),
                    child: Text(
                      'Get started',
                      style: body(size: 16, bold: true, color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(height: 40 * scale),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HarvestArt extends StatelessWidget {
  const HarvestArt({super.key});

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 850),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: .42, end: 1),
      builder: (context, scale, child) => Stack(
        alignment: Alignment.center,
        children: [
          Transform.scale(
            scale: scale,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xffd6f4d3),
                shape: BoxShape.circle,
              ),
              child: SizedBox.expand(),
            ),
          ),
          Transform.scale(scale: .7 + .3 * scale, child: child),
        ],
      ),
      child: Image.asset('assets/images/harvest.png', fit: BoxFit.contain),
    ),
  );
}
