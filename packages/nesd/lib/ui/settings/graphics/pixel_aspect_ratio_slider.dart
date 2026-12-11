import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/focus_on_hover.dart';
import 'package:nesd/ui/common/settings_tile.dart';
import 'package:nesd/ui/settings/settings.dart';

class const PixelAspectRatioSlider({final bool enabled = true, super.key})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setting = ref.watch(
      settingsControllerProvider.select((s) => s.customPixelAspectRatio),
    );
    final controller = ref.read(settingsControllerProvider.notifier);

    return FocusOnHover(
      child: SliderSettingsTile(
        enabled: enabled,
        label: 'Custom Pixel Aspect Ratio',
        onTap: () => controller.customPixelAspectRatio = 1.0,
        onChanged: (value) => controller.customPixelAspectRatio = value / 10.0,
        value: setting * 10.0,
        displayValue: setting.toStringAsFixed(1),
        min: 5.0, // 0.5
        max: 20.0, // 2.0
        step: 1,
      ),
    );
  }
}
