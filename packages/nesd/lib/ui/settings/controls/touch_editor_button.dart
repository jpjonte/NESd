import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/focus_on_hover.dart';
import 'package:nesd/ui/common/settings_tile.dart';
import 'package:nesd/ui/router/router.dart';
import 'package:nesd/ui/settings/settings.dart';

class const TouchEditorButton({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final touchControlsActive = ref.watch(
      settingsControllerProvider.select((s) => s.showTouchControls),
    );

    return FocusOnHover(
      child: ButtonSettingsTile(
        title: const Text('Edit touch controls'),
        onPressed: touchControlsActive
            ? () => ref.read(routerProvider).navigate(const TouchEditorRoute())
            : null,
      ),
    );
  }
}
