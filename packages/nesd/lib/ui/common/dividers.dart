import 'package:material_ui/material_ui.dart';

class const NesdVerticalDivider({final double height = 16})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(height: height);
  }
}

class const DividedColumn({
  required final List<Widget> children,
  final MainAxisAlignment mainAxisAlignment = MainAxisAlignment.start,
  final MainAxisSize mainAxisSize = MainAxisSize.max,
  final CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
  final TextDirection? textDirection,
  final VerticalDirection verticalDirection = VerticalDirection.down,
  final TextBaseline? textBaseline,
  final Widget divider = const NesdVerticalDivider(),
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: mainAxisAlignment,
      mainAxisSize: mainAxisSize,
      crossAxisAlignment: crossAxisAlignment,
      textDirection: textDirection,
      verticalDirection: verticalDirection,
      textBaseline: textBaseline,
      children: children
          .expand((child) => [child, divider])
          .take(children.length * 2 - 1)
          .toList(),
    );
  }
}
