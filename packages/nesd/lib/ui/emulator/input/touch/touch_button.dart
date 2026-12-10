import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/emulator/input/action_handler.dart';
import 'package:nesd/ui/emulator/input/input_action.dart';
import 'package:nesd/ui/emulator/input/touch/touch_controls.dart';
import 'package:nesd/ui/emulator/input/touch/touch_input_config.dart';
import 'package:nesd/ui/settings/settings.dart';
import 'package:nesd/ui/theme/base.dart';

enum TouchButtonShape { circle, rectangle }

class const TouchButton({
  required final double width,
  required final double height,
  required final String label,
  required final Decoration Function(Color) decorationBuilder,
  required final TouchInputConfig config,
  final InputAction? action,
  super.key,
}) extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = useState(false);
    final actionStream = ref.watch(actionStreamProvider);
    final vibrate = ref.watch(
      settingsControllerProvider.select((s) => s.touchVibration),
    );

    void up() {
      active.value = false;

      if (action case final action?) {
        actionStream.add(
          InputActionEvent(
            action: action,
            value: 0.0,
            bindingType: config.bindingType,
          ),
        );
      }
    }

    final color = active.value ? touchInputColorActive : touchInputColor;

    return GestureDetector(
      onTapDown: (_) {
        active.value = true;

        if (vibrate) {
          unawaited(HapticFeedback.lightImpact());
        }

        if (action case final action?) {
          actionStream.add(
            InputActionEvent(
              action: action,
              value: 1.0,
              bindingType: config.bindingType,
            ),
          );
        }
      },
      onTapCancel: up,
      onTapUp: (_) => up(),
      child: Container(
        width: width,
        height: height,
        decoration: decorationBuilder(color),
        child: Center(
          child: Text(
            label,
            style: baseTextStyle.copyWith(
              color: Colors.white,
              fontVariations: const [FontVariation.weight(700)],
            ),
          ),
        ),
      ),
    );
  }
}
