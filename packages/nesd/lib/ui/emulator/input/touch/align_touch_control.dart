import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/emulator/input/touch/touch_controls.dart';

class const AlignTouchControl({
  required final Alignment alignment,
  required final double width,
  required final double height,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final touchArea = TouchArea.of(context);

    final halfWidth = touchArea.halfSize.width;
    final halfHeight = touchArea.halfSize.height;

    final center = touchArea.center;

    final x = center.dx + alignment.x * halfWidth;
    final y = center.dy + alignment.y * halfHeight;

    return Positioned(left: x - width / 2, top: y - height / 2, child: child);
  }
}
