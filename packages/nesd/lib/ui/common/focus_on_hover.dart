import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class const FocusOnHover({
  required final Widget child,
  final MouseCursor? cursor,
  final FocusNode? focusNode,
  final FocusOnKeyEventCallback? onKeyEvent,
  final ValueChanged<bool>? onFocusChange,
  super.key,
}) extends HookWidget {
  @override
  Widget build(BuildContext context) {
    // hooks must always be called
    final ownFocusNode = useFocusNode(skipTraversal: true);
    final focusNode = this.focusNode ?? ownFocusNode;

    return Focus(
      focusNode: focusNode,
      onKeyEvent: onKeyEvent,
      skipTraversal: true,
      onFocusChange: onFocusChange,
      child: MouseRegion(
        cursor: cursor ?? MouseCursor.defer,
        onHover: (_) {
          if (!focusNode.hasFocus) {
            focusNode.traversalDescendants.firstOrNull?.requestFocus();
          }
        },
        child: child,
      ),
    );
  }
}
