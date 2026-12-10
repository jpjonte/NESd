import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/dividers.dart';
import 'package:nesd/ui/emulator/input/touch/touch_input_config.dart';
import 'package:nesd/ui/settings/controls/touch/forms/form_row.dart';
import 'package:nesd/ui/settings/controls/touch/touch_editor_state.dart';

class const RectangleButtonForm({
  required final RectangleButtonConfig config,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(touchEditorStateProvider.notifier);

    return DividedColumn(
      mainAxisSize: MainAxisSize.min,
      children: [
        SliderRow(
          label: 'Width',
          min: 20,
          max: 400,
          value: config.width,
          onChanged: (value) =>
              controller.update(config.copyWith(width: value)),
        ),
        SliderRow(
          label: 'Height',
          min: 20,
          max: 400,
          value: config.height,
          onChanged: (value) =>
              controller.update(config.copyWith(height: value)),
        ),
        TextFieldRow(
          label: 'Label',
          value: config.label,
          onChanged: (label) =>
              controller.update(config.copyWith(label: label)),
        ),
        ActionDropDownRow(
          action: config.action,
          onChanged: (action) =>
              controller.update(config.copyWith(action: action)),
        ),
      ],
    );
  }
}
