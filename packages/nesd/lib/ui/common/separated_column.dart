import 'package:material_ui/material_ui.dart';

class const SeparatedColumn({
  required final List<Widget> children,
  final Widget Function(int index)? separatorBuilder,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: children.asMap().entries.expand((entry) {
        final index = entry.key;
        final child = entry.value;

        return [
          if (separatorBuilder case final builder? when index > 0)
            builder(index - 1),
          child,
        ];
      }).toList(),
    );
  }
}
