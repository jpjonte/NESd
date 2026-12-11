import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/focus_on_hover.dart';
import 'package:nesd/ui/common/settings_tile.dart';
import 'package:nesd/ui/settings/settings.dart';

class const AutoSaveSwitch({super.key}) extends ConsumerWidget {
  static const subtitle = 'Save to slot 0 on a timer and when quitting';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setting = ref.watch(
      settingsControllerProvider.select((s) => s.autoSave),
    );
    final controller = ref.read(settingsControllerProvider.notifier);

    return FocusOnHover(
      child: SwitchSettingsTile(
        title: const Text('Auto Save'),
        subtitle: const Text(subtitle),
        value: setting,
        onChanged: (value) => controller.autoSave = value,
      ),
    );
  }
}
