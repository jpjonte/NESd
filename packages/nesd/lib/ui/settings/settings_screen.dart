import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/hints/input_hint_bar.dart';
import 'package:nesd/ui/common/nesd_app_bar.dart';
import 'package:nesd/ui/common/nesd_scaffold.dart';
import 'package:nesd/ui/emulator/input/input_action.dart';
import 'package:nesd/ui/emulator/tools/emulator_tool.dart';
import 'package:nesd/ui/settings/navigation/settings_navigation.dart';
import 'package:nesd/ui/settings/navigation/stacked_settings.dart';
import 'package:nesd/ui/settings/navigation/two_pane_settings.dart';

@RoutePage()
class const SettingsScreen({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final twoPane = MediaQuery.sizeOf(context).width >= settingsTwoPaneMinWidth;

    final category = ref.watch(
      settingsNavigationProvider.select((s) => s.category),
    );

    final title = twoPane || category == null ? 'Settings' : category.title;

    final theme = Theme.of(context);

    return NesdScaffold(
      hints: [
        navigateHint,
        const InputHint(actions: [inputLeft, inputRight], label: 'Adjust'),
        const InputHint(actions: [confirm], label: 'Change'),
        if (twoPane || category != null)
          const InputHint(
            actions: [previousTab, nextTab],
            label: 'Switch category',
          ),
        backHint,
      ],
      appBar: NesdAppBar(
        title: Text(
          title,
          style: TextStyle(
            color: theme.colorScheme.primary,
            fontVariations: const [FontVariation.weight(700)],
          ),
        ),
      ),
      body: twoPane ? const TwoPaneSettings() : const StackedSettings(),
    );
  }
}
