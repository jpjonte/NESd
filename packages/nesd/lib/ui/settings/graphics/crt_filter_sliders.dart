import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/focus_on_hover.dart';
import 'package:nesd/ui/common/settings_tile.dart';
import 'package:nesd/ui/emulator/video_filter/crt_filter_settings.dart';
import 'package:nesd/ui/settings/settings.dart';

class const ScanlineIntensitySlider({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _CrtSlider(
      label: 'Scanline Intensity',
      value: (crt) => crt.scanlineIntensity,
      update: (crt, value) => crt.copyWith(scanlineIntensity: value),
      max: 1,
      defaultValue: 0.35,
    );
  }
}

class const MaskStrengthSlider({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _CrtSlider(
      label: 'Mask Strength',
      value: (crt) => crt.maskStrength,
      update: (crt, value) => crt.copyWith(maskStrength: value),
      max: 1,
      defaultValue: 0.25,
    );
  }
}

class const CurvatureSlider({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _CrtSlider(
      label: 'Curvature',
      value: (crt) => crt.curvature,
      update: (crt, value) => crt.copyWith(curvature: value),
      max: 0.25,
      defaultValue: 0,
    );
  }
}

class const _CrtSlider({
  required final String label,
  required final double Function(CrtFilterSettings) value,
  required final CrtFilterSettings Function(CrtFilterSettings, double) update,
  required final double max,
  required final double defaultValue,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crt = ref.watch(
      settingsControllerProvider.select((s) => s.crtFilter),
    );
    final controller = ref.read(settingsControllerProvider.notifier);
    final current = value(crt);

    void set(double newValue) {
      controller.crtFilter = update(crt, newValue.clamp(0.0, max));
    }

    return FocusOnHover(
      child: SliderSettingsTile(
        label: label,
        onTap: () => set(defaultValue),
        onChanged: (sliderValue) => set(sliderValue / 100),
        value: current * 100,
        displayValue: '${(current * 100).round()}%',
        max: max * 100,
        step: 5,
      ),
    );
  }
}
