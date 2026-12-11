import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/nes/fast_forward_speed.dart';
import 'package:nesd/ui/common/focus_on_hover.dart';
import 'package:nesd/ui/common/segmented_settings_tile.dart';
import 'package:nesd/ui/settings/settings.dart';

extension on FastForwardSpeed {
  String get label => switch (this) {
    .x2 => '2×',
    .x3 => '3×',
    .x4 => '4×',
    .max => 'Max',
  };
}

class const FastForwardSpeedSelector({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setting = ref.watch(
      settingsControllerProvider.select((s) => s.fastForwardSpeed),
    );
    final controller = ref.read(settingsControllerProvider.notifier);

    return FocusOnHover(
      child: SegmentedSettingsTile<FastForwardSpeed>(
        title: const Text('Fast Forward Speed'),
        values: FastForwardSpeed.values,
        value: setting,
        onChanged: (value) => controller.fastForwardSpeed = value,
        label: (value) => value.label,
      ),
    );
  }
}
