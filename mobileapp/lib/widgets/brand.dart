import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/constants/colors.dart';

const green = AppColors.farmerGreen;
const ink = AppColors.textPrimary;
const muted = AppColors.textSecondary;
const shadow = BoxShadow(
  color: Color(0x0d000000),
  offset: Offset(0, 1),
  blurRadius: 2,
);

TextStyle body({double size = 14, Color color = ink, bool bold = false}) =>
    TextStyle(
      fontFamily: 'Lato',
      fontSize: size,
      color: color,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      height: size == 12
          ? 16 / 12
          : size == 11
          ? 14 / 11
          : 20 / 14,
      letterSpacing: size == 12
          ? .2
          : size == 11
          ? .3
          : .1,
    );

TextStyle titleStyle(double size, {Color color = ink}) => TextStyle(
  fontFamily: 'Wix Madefor Display',
  fontSize: size,
  color: color,
  fontWeight: size >= 22 ? FontWeight.w700 : FontWeight.w600,
  fontVariations: [FontVariation('wght', size >= 22 ? 700 : 600)],
  height: size == 22
      ? 28 / 22
      : size == 18
      ? 24 / 18
      : 22 / 16,
  letterSpacing: size == 22
      ? -.2
      : size == 18
      ? -.1
      : 0,
);

Widget graphic(String icon) =>
    SvgPicture.asset('assets/icons/$icon.svg', excludeFromSemantics: true);

Widget brandMark([double size = 28]) => Container(
  width: size,
  height: size,
  alignment: Alignment.center,
  decoration: BoxDecoration(
    color: green,
    borderRadius: BorderRadius.circular(
      size == 36 || size == 32 ? 12 : size / 4,
    ),
  ),
  child: size > 36
      ? Transform.scale(scale: size / 36, child: graphic('logo20'))
      : graphic(size == 36 ? 'logo20' : 'logo16'),
);

Widget brand() => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    brandMark(),
    const SizedBox(width: 4),
    Text('AgriHub', style: titleStyle(16, color: green)),
  ],
);

Widget link(
  String label,
  VoidCallback tap, {
  double size = 12,
  bool underline = false,
}) => TextButton(
  style: TextButton.styleFrom(
    foregroundColor: green,
    padding: EdgeInsets.zero,
    minimumSize: const Size(0, 20),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  ),
  onPressed: tap,
  child: Text(
    label,
    style: body(
      size: size,
      bold: true,
      color: green,
    ).copyWith(decoration: underline ? TextDecoration.underline : null),
  ),
);
