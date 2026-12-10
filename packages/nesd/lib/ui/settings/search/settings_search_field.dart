import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/focus_on_hover.dart';

class const SettingsSearchField({
  required final String value,
  required final ValueChanged<String> onChanged,
  required final VoidCallback onSubmitted,
  super.key,
}) extends HookWidget {
  static const fieldKey = Key('settings-search-field');
  static const clearKey = Key('settings-search-clear');

  @override
  Widget build(BuildContext context) {
    final controller = useTextEditingController(text: value);
    final focused = useState(false);

    useEffect(() {
      if (controller.text != value) {
        controller.text = value;
      }

      return null;
    }, [value]);

    final colorScheme = Theme.of(context).colorScheme;
    final foreground = focused.value ? colorScheme.onPrimary : null;

    void clear() {
      controller.clear();

      onChanged('');
    }

    return Actions(
      actions: {
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (intent) {
            if (value.isNotEmpty) {
              clear();

              return null;
            }

            return Actions.maybeInvoke(context, intent);
          },
        ),
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            onSubmitted();

            return null;
          },
        ),
      },
      child: FocusOnHover(
        onFocusChange: (hasFocus) => focused.value = hasFocus,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          color: focused.value ? colorScheme.primary : colorScheme.surface,
          child: TextField(
            key: fieldKey,
            controller: controller,
            onChanged: onChanged,
            onSubmitted: (_) => onSubmitted(),
            textInputAction: TextInputAction.search,
            cursorColor: foreground,
            style: TextStyle(color: foreground),
            decoration: InputDecoration(
              hintText: 'Search settings',
              hintStyle: TextStyle(
                color: focused.value ? Colors.grey[300] : null,
              ),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 8,
              ),
              prefixIcon: Icon(Icons.search, size: 18, color: foreground),
              suffixIcon: value.isEmpty
                  ? null
                  : IconButton(
                      key: clearKey,
                      onPressed: clear,
                      icon: Icon(Icons.close, size: 18, color: foreground),
                      tooltip: 'Clear search',
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
