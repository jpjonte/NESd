import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/nes/ppu/palette/ntsc_palette_settings.dart';
import 'package:nesd/ui/common/focus_on_hover.dart';
import 'package:nesd/ui/common/settings_tile.dart';
import 'package:nesd/ui/settings/settings.dart';

class const HueSlider({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => _NtscSlider(
    label: 'Hue',
    value: (s) => s.hue,
    update: (s, value) => s.copyWith(hue: value),
    min: -6,
    max: 6,
    defaultValue: 0,
  );
}

class const SaturationSlider({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => _NtscSlider(
    label: 'Saturation',
    value: (s) => s.saturation,
    update: (s, value) => s.copyWith(saturation: value),
    min: 0,
    max: 2,
    defaultValue: 1,
  );
}

class const ContrastSlider({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => _NtscSlider(
    label: 'Contrast',
    value: (s) => s.contrast,
    update: (s, value) => s.copyWith(contrast: value),
    min: 0,
    max: 2,
    defaultValue: 1,
  );
}

class const BrightnessSlider({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => _NtscSlider(
    label: 'Brightness',
    value: (s) => s.brightness,
    update: (s, value) => s.copyWith(brightness: value),
    min: 0,
    max: 2,
    defaultValue: 1,
  );
}

class const GammaSlider({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => _NtscSlider(
    label: 'Gamma',
    value: (s) => s.gamma,
    update: (s, value) => s.copyWith(gamma: value),
    min: 1,
    max: 3,
    defaultValue: 1.8,
  );
}

class const _NtscSlider({
  required final String label,
  required final double Function(NtscPaletteSettings) value,
  required final NtscPaletteSettings Function(NtscPaletteSettings, double)
  update,
  required final double min,
  required final double max,
  required final double defaultValue,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(
      settingsControllerProvider.select((s) => s.ntscPalette),
    );
    final controller = ref.read(settingsControllerProvider.notifier);
    final current = value(settings);

    void set(double newValue) {
      controller.ntscPalette = update(settings, newValue.clamp(min, max));
    }

    final step = (max - min) / 20;

    return FocusOnHover(
      child: SliderSettingsTile(
        label: label,
        onTap: () => set(defaultValue),
        onChanged: set,
        value: current,
        displayValue: current.toStringAsFixed(2),
        min: min,
        max: max,
        step: step,
      ),
    );
  }
}
