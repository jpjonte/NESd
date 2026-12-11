import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/emulator/input/touch/align_touch_control.dart';
import 'package:nesd/ui/emulator/input/touch/touch_button.dart';
import 'package:nesd/ui/emulator/input/touch/touch_input_config.dart';

class const RectangleButton({
  required final RectangleButtonConfig config,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AlignTouchControl(
      alignment: Alignment(config.x, config.y),
      width: config.width,
      height: config.height,
      child: TouchButton(
        width: config.width,
        height: config.height,
        label: config.label,
        action: config.action,
        config: config,
        decorationBuilder: (color) =>
            BoxDecoration(borderRadius: BorderRadius.circular(8), color: color),
      ),
    );
  }
}
