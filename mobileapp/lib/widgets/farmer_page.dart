import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/constants/colors.dart';
import 'brand.dart';

class FarmerPage extends StatelessWidget {
  final String title;
  final bool busy;
  final List<Widget> children;
  final List<Widget> actions;
  final bool back;
  final Future<void> Function()? onRefresh;
  final Widget? navigation;

  const FarmerPage({
    super.key,
    required this.title,
    required this.busy,
    required this.children,
    this.actions = const [],
    this.back = false,
    this.onRefresh,
    this.navigation,
  });

  @override
  Widget build(BuildContext context) {
    final content = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: children,
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: AbsorbPointer(
              absorbing: busy,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AppColors.divider),
                      ),
                    ),
                    child: Row(
                      children: [
                        if (back)
                          IconButton(
                            style: IconButton.styleFrom(
                              minimumSize: const Size.square(36),
                              padding: EdgeInsets.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            tooltip: 'Back',
                            onPressed: () => Navigator.pop(context),
                            icon: graphic('back'),
                          )
                        else
                          brandMark(32),
                        const SizedBox(width: 8),
                        Expanded(child: Text(title, style: titleStyle(18))),
                        ...actions,
                      ],
                    ),
                  ),
                  if (busy) const LinearProgressIndicator(),
                  Expanded(
                    child: onRefresh == null
                        ? content
                        : RefreshIndicator(
                            onRefresh: onRefresh!,
                            child: content,
                          ),
                  ),
                  ?navigation,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void showError(BuildContext context, Object error) {
  final message = error is String
      ? error
      : 'Cannot reach AgriHub. Check your connection and retry.';
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
