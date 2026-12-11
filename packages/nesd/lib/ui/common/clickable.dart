import 'package:cupertino_ui/cupertino_ui.dart';

class const Clickable({
  super.key,
  final VoidCallback? onTap,
  final GestureTapDownCallback? onTapDown,
  final GestureTapUpCallback? onTapUp,
  final GestureTapCancelCallback? onTapCancel,
  final VoidCallback? onDoubleTap,
  final VoidCallback? onLongPress,
  final Widget? child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        onTapDown: onTapDown,
        onTapUp: onTapUp,
        onTapCancel: onTapCancel,
        onDoubleTap: onDoubleTap,
        onLongPress: onLongPress,
        child: child,
      ),
    );
  }
}
