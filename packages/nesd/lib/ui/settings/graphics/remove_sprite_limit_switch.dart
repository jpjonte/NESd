import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/focus_on_hover.dart';
import 'package:nesd/ui/common/settings_tile.dart';
import 'package:nesd/ui/settings/settings.dart';

class const RemoveSpriteLimitSwitch({super.key}) extends ConsumerWidget {
  static const subtitle =
      'Remove the limit of 8 sprites per line, reducing flicker ';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setting = ref.watch(
      settingsControllerProvider.select((s) => s.removeSpriteLimit),
    );
    final controller = ref.read(settingsControllerProvider.notifier);

    return FocusOnHover(
      child: SwitchSettingsTile(
        title: const Text('Remove Sprite Limit'),
        subtitle: const Text(subtitle),
        value: setting,
        onChanged: (value) => controller.removeSpriteLimit = value,
      ),
    );
  }
}
