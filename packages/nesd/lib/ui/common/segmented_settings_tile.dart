import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/settings_tile.dart';

class const SegmentedSettingsTile<T>({
  required final Widget title,
  required final List<T> values,
  required final T value,
  required final ValueChanged<T> onChanged,
  required final String Function(T value) label,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final index = values.indexOf(value);

    void select(int target) {
      if (target != index) {
        onChanged(values[target]);
      }
    }

    return SettingsTile(
      title: title,
      adaptive: true,
      onTap: () => select((index + 1) % values.length),
      onDecrease: () => select(index > 0 ? index - 1 : index),
      onIncrease: () => select(index < values.length - 1 ? index + 1 : index),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: SegmentedButton<T>(
            showSelectedIcon: false,
            onSelectionChanged: (selected) => onChanged(selected.first),
            segments: [
              for (final candidate in values)
                ButtonSegment(
                  label: Center(
                    child: Text(
                      label(candidate),
                      style: const TextStyle(
                        fontVariations: [FontVariation.weight(700)],
                      ),
                    ),
                  ),
                  value: candidate,
                ),
            ],
            selected: {value},
          ),
        ),
      ),
    );
  }
}
