import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/focus_on_hover.dart';
import 'package:nesd/ui/theme/base.dart';

class const NesdButton({
  required final Widget child,
  final bool autofocus = false,
  final Icon? icon,
  final VoidCallback? onPressed,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FocusOnHover(
      child: DefaultTextStyle(
        style: baseTextStyle.copyWith(
          fontVariations: const [FontVariation.weight(700)],
        ),
        child: SizedBox(
          width: 200,
          child: icon != null
              ? FilledButton.icon(
                  autofocus: autofocus,
                  onPressed: onPressed,
                  icon: icon,
                  label: child,
                )
              : FilledButton(
                  autofocus: autofocus,
                  onPressed: onPressed,
                  child: child,
                ),
        ),
      ),
    );
  }
}
