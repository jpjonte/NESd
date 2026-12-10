import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/focus_on_hover.dart';
import 'package:nesd/ui/common/settings_tile.dart';
import 'package:nesd/ui/emulator/overscan.dart';
import 'package:nesd/ui/settings/settings.dart';

class const OverscanSliders({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OverscanTopSlider(),
        OverscanBottomSlider(),
        OverscanLeftSlider(),
        OverscanRightSlider(),
      ],
    );
  }
}

class const OverscanTopSlider({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _OverscanSlider(
      label: 'Overscan Top',
      value: (overscan) => overscan.top,
      update: (overscan, value) => overscan.copyWith(top: value),
      defaultValue: 8,
    );
  }
}

class const OverscanBottomSlider({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _OverscanSlider(
      label: 'Overscan Bottom',
      value: (overscan) => overscan.bottom,
      update: (overscan, value) => overscan.copyWith(bottom: value),
      defaultValue: 8,
    );
  }
}

class const OverscanLeftSlider({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _OverscanSlider(
      label: 'Overscan Left',
      value: (overscan) => overscan.left,
      update: (overscan, value) => overscan.copyWith(left: value),
      defaultValue: 0,
    );
  }
}

class const OverscanRightSlider({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _OverscanSlider(
      label: 'Overscan Right',
      value: (overscan) => overscan.right,
      update: (overscan, value) => overscan.copyWith(right: value),
      defaultValue: 0,
    );
  }
}

class const _OverscanSlider({
  required final String label,
  required final int Function(Overscan) value,
  required final Overscan Function(Overscan, int) update,
  required final int defaultValue,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overscan = ref.watch(
      settingsControllerProvider.select((s) => s.overscan),
    );
    final controller = ref.read(settingsControllerProvider.notifier);
    final current = value(overscan);

    void set(int newValue) {
      controller.overscan = update(overscan, newValue);
    }

    return FocusOnHover(
      child: SliderSettingsTile(
        label: label,
        onTap: () => set(defaultValue),
        onChanged: (sliderValue) => set(sliderValue.round()),
        value: current.toDouble(),
        displayValue: '$current px',
        max: maxOverscan.toDouble(),
        step: 1,
      ),
    );
  }
}
