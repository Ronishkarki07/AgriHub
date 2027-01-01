import 'package:material_ui/material_ui.dart';
import 'brand.dart';

class AuthLayout extends StatelessWidget {
  final List<Widget> children;
  final Widget? footer;
  final bool busy;

  const AuthLayout({
    super.key,
    required this.children,
    this.footer,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: AbsorbPointer(
              absorbing: busy,
              child: LayoutBuilder(
                builder: (context, space) => SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: space.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: children,
                          ),
                          if (footer != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 24),
                              child: footer,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget authHeader(String label, VoidCallback onBack, {String icon = 'back'}) =>
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: onBack,
          child: SizedBox(
            height: 28,
            child: Row(
              children: [
                graphic(icon),
                const SizedBox(width: 4),
                Text(label, style: body(size: 12, bold: true, color: green)),
              ],
            ),
          ),
        ),
        brand(),
      ],
    );
Widget authTitle(String title, String subtitle) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(title, style: titleStyle(22)),
    const SizedBox(height: 4),
    Text(subtitle, style: body(color: muted)),
  ],
);

Widget accountLink(String question, String label, VoidCallback onTap) => Wrap(
  alignment: WrapAlignment.center,
  spacing: 5,
  children: [
    Text(question, style: body(color: muted)),
    link(label, onTap, size: 14),
  ],
);
