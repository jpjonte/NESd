import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/emulator/input/touch/align_touch_control.dart';
import 'package:nesd/ui/emulator/input/touch/touch_button.dart';
import 'package:nesd/ui/emulator/input/touch/touch_input_config.dart';

class const CircleButton({required final CircleButtonConfig config, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AlignTouchControl(
      alignment: Alignment(config.x, config.y),
      width: config.size,
      height: config.size,
      child: TouchButton(
        width: config.size,
        height: config.size,
        label: config.label,
        action: config.action,
        config: config,
        decorationBuilder: (color) =>
            BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}
