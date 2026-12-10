import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/nesd_button.dart';
import 'package:nesd/ui/emulator/input/action/all_actions.dart';
import 'package:nesd/ui/emulator/input/input_action.dart';

class const FormRow({
  required final String label,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Focus(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontVariations: [FontVariation.weight(700)],
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class const TextFieldRow({
  required final String label,
  required final String value,
  required final void Function(String) onChanged,
  super.key,
}) extends HookWidget {
  @override
  Widget build(BuildContext context) {
    final controller = useTextEditingController(text: value);

    return FormRow(
      label: label,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 8),
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}

class const ButtonRow({
  required final String label,
  required final IconData icon,
  required final void Function() onPressed,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return NesdButton(
      icon: Icon(icon),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}

class const SliderRow({
  required final String label,
  required final double value,
  required final void Function(double) onChanged,
  required final double min,
  required final double max,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FormRow(
      label: label,
      child: Slider(value: value, min: min, max: max, onChanged: onChanged),
    );
  }
}

class const ActionDropDownRow({
  required final InputAction? action,
  required final void Function(InputAction?) onChanged,
  final String? label,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FormRow(
      label: label ?? 'Action',
      child: DropdownButtonHideUnderline(
        child: InputDecorator(
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(),
          ),
          child: DropdownButton<InputAction?>(
            value: action,
            onChanged: onChanged,
            borderRadius: BorderRadius.circular(8),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            items: [
              const DropdownMenuItem(child: Text('None')),
              for (final action in allActions)
                DropdownMenuItem(value: action, child: Text(action.title)),
            ],
          ),
        ),
      ),
    );
  }
}
