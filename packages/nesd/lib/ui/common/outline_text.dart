import 'dart:ui';

import 'package:material_ui/material_ui.dart';

class const StrokeText(
  final String text, {
  final TextStyle? style,
  final TextAlign? textAlign,
  final TextOverflow? overflow,
  final double strokeWidth = 0.75,
  final Color strokeColor = Colors.black,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Text(
          text,
          textAlign: textAlign,
          overflow: overflow,
          style: (style ?? const TextStyle()).copyWith(
            foreground: Paint()
              ..imageFilter = ImageFilter.dilate(
                radiusX: strokeWidth,
                radiusY: strokeWidth,
              )
              ..filterQuality = FilterQuality.high
              ..isAntiAlias = true
              ..color = strokeColor,
          ),
        ),
        Text(text, textAlign: textAlign, overflow: overflow, style: style),
      ],
    );
  }
}
