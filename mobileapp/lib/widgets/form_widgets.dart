import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/constants/colors.dart';
import 'brand.dart';

Widget field(
  String label,
  TextEditingController controller, {
  String? hint,
  String? icon,
  Widget? suffix,
  bool obscure = false,
  TextInputType? keyboard,
  String? Function(String?)? validate,
  ValueChanged<String>? onSubmitted,
  List<String>? autofill,
}) {
  OutlineInputBorder outline(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: body(size: 12, bold: true)),
      const SizedBox(height: 4),
      TextFormField(
        key: ValueKey(label),
        controller: controller,
        validator: validate,
        onFieldSubmitted: onSubmitted,
        obscureText: obscure,
        keyboardType: keyboard,
        autocorrect: false,
        enableSuggestions: !obscure,
        autofillHints: autofill,
        textInputAction: onSubmitted == null
            ? TextInputAction.next
            : TextInputAction.done,
        style: body(),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: body(
            color: icon == null ? AppColors.hint : const Color(0xb3404942),
          ),
          filled: true,
          fillColor: Colors.white,
          isDense: true,
          errorMaxLines: 3,
          contentPadding: EdgeInsets.symmetric(
            horizontal: icon == null ? (obscure ? 8 : 16) : 0,
            vertical: 12,
          ),
          border: outline(AppColors.outline),
          enabledBorder: outline(AppColors.outline),
          focusedBorder: outline(green),
          prefixIcon: icon == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(left: 12, right: 5),
                  child: graphic(icon),
                ),
          prefixIconConstraints: const BoxConstraints.tightFor(width: 37),
          suffixIcon: suffix,
          suffixIconConstraints: const BoxConstraints(
            minWidth: 44,
            maxWidth: 44,
            maxHeight: 42,
          ),
        ),
      ),
    ],
  );
}

Widget panel(
  List<Widget> children, {
  Color color = Colors.white,
  EdgeInsets padding = const EdgeInsets.all(16),
}) => Container(
  margin: const EdgeInsets.only(bottom: 16),
  padding: padding,
  decoration: BoxDecoration(
    color: color,
    border: Border.all(color: AppColors.divider),
    borderRadius: BorderRadius.circular(16),
    boxShadow: const [shadow],
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: children,
  ),
);

Widget heading(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 8),
  child: Text(text, style: titleStyle(16)),
);

Widget detail(
  String label,
  String? value, {
  bool mono = false,
  double padding = 8,
}) => Padding(
  padding: EdgeInsets.symmetric(vertical: padding),
  child: Row(
    children: [
      Text(label, style: body(color: muted)),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          value ?? '—',
          textAlign: TextAlign.end,
          style: mono
              ? const TextStyle(
                  fontFamily: 'Spline Sans Mono',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 18 / 13,
                )
              : body(size: 12, bold: true),
        ),
      ),
    ],
  ),
);

Widget action(String text, VoidCallback? onPressed, {bool arrow = false}) =>
    FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        backgroundColor: green,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(text, style: body(color: Colors.white, bold: true)),
          ),
          if (arrow) ...[const SizedBox(width: 8), graphic('forward')],
        ],
      ),
    );
