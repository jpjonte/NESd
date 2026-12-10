import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/nes/apu/mixer_settings.dart';
import 'package:nesd/ui/common/focus_on_hover.dart';
import 'package:nesd/ui/common/settings_tile.dart';
import 'package:nesd/ui/settings/settings.dart';

class const MixerSliders({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Pulse1GainSlider(),
        Pulse2GainSlider(),
        TriangleGainSlider(),
        NoiseGainSlider(),
        DmcGainSlider(),
        Mmc5GainSlider(),
        Namco163GainSlider(),
        Sunsoft5BGainSlider(),
      ],
    );
  }
}

class const Pulse1GainSlider({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _MixerSlider(
    label: 'Pulse 1',
    value: (mixer) => mixer.pulse1,
    update: (mixer, value) => mixer.copyWith(pulse1: value),
  );
}

class const Pulse2GainSlider({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _MixerSlider(
    label: 'Pulse 2',
    value: (mixer) => mixer.pulse2,
    update: (mixer, value) => mixer.copyWith(pulse2: value),
  );
}

class const TriangleGainSlider({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _MixerSlider(
    label: 'Triangle',
    value: (mixer) => mixer.triangle,
    update: (mixer, value) => mixer.copyWith(triangle: value),
  );
}

class const NoiseGainSlider({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _MixerSlider(
    label: 'Noise',
    value: (mixer) => mixer.noise,
    update: (mixer, value) => mixer.copyWith(noise: value),
  );
}

class const DmcGainSlider({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _MixerSlider(
    label: 'DMC',
    value: (mixer) => mixer.dmc,
    update: (mixer, value) => mixer.copyWith(dmc: value),
  );
}

class const Mmc5GainSlider({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _MixerSlider(
    label: 'MMC5',
    value: (mixer) => mixer.mmc5,
    update: (mixer, value) => mixer.copyWith(mmc5: value),
  );
}

class const Namco163GainSlider({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _MixerSlider(
    label: 'Namco 163',
    value: (mixer) => mixer.namco163,
    update: (mixer, value) => mixer.copyWith(namco163: value),
  );
}

class const Sunsoft5BGainSlider({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _MixerSlider(
    label: 'Sunsoft 5B',
    value: (mixer) => mixer.sunsoft5b,
    update: (mixer, value) => mixer.copyWith(sunsoft5b: value),
  );
}

class const _MixerSlider({
  required final String label,
  required final double Function(MixerSettings) value,
  required final MixerSettings Function(MixerSettings, double) update,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mixer = ref.watch(settingsControllerProvider.select((s) => s.mixer));
    final controller = ref.read(settingsControllerProvider.notifier);
    final current = value(mixer);

    void set(double newValue) {
      controller.mixer = update(mixer, newValue);
    }

    return FocusOnHover(
      child: SliderSettingsTile(
        label: label,
        onTap: () => set(1),
        onChanged: set,
        value: current,
        displayValue: (current * 100).toStringAsFixed(0),
        step: 0.05,
      ),
    );
  }
}
