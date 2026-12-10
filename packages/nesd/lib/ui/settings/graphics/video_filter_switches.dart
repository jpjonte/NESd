import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/focus_on_hover.dart';
import 'package:nesd/ui/common/settings_tile.dart';
import 'package:nesd/ui/emulator/video_filter/video_filter.dart';
import 'package:nesd/ui/settings/settings.dart';

class const UpscalingFilterSwitch({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const _VideoFilterSwitch(
      filter: VideoFilter.xbr,
      title: 'Upscaling (xBR)',
    );
  }
}

class const SmoothingFilterSwitch({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const _VideoFilterSwitch(
      filter: VideoFilter.smooth,
      title: 'Smoothing',
    );
  }
}

class const CrtFilterSwitch({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const _VideoFilterSwitch(
      filter: VideoFilter.crt,
      title: 'CRT effect',
    );
  }
}

class const _VideoFilterSwitch({
  required final VideoFilter filter,
  required final String title,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(
      settingsControllerProvider.select((s) => s.videoFilters.contains(filter)),
    );
    final controller = ref.read(settingsControllerProvider.notifier);

    return FocusOnHover(
      child: SwitchSettingsTile(
        title: Text(title),
        value: enabled,
        onChanged: (value) =>
            controller.toggleVideoFilter(filter, enabled: value),
      ),
    );
  }
}
