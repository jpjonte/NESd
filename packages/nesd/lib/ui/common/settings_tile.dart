import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/nesd_button.dart';
import 'package:nesd/ui/emulator/input/intents.dart';

class const SettingsTile({
  required final Widget child,
  final Widget? title,
  final Widget? subtitle,
  final bool enabled = true,
  final bool adaptive = false,
  final GestureTapCallback? onTap,
  final VoidCallback? onDecrease,
  final VoidCallback? onIncrease,
  final VoidCallback? onSecondary,
  final FocusNode? focusNode,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final focus = Focus.of(context);

    final titleColor = switch ((enabled, focus.hasFocus)) {
      (true, true) => theme.colorScheme.onPrimary,
      (true, false) => null,
      (false, _) => theme.disabledColor,
    };

    final defaultTextStyle = DefaultTextStyle.of(context);

    final wrappedTitle = DefaultTextStyle(
      style: defaultTextStyle.style.copyWith(
        color: titleColor,
        fontSize: 15,
        fontVariations: const [FontVariation.weight(700)],
      ),
      child: title ?? const SizedBox(),
    );

    final wrappedSubtitle = DefaultTextStyle(
      style: defaultTextStyle.style.copyWith(
        color: titleColor ?? theme.textTheme.labelMedium?.color,
        fontSize: 14,
      ),
      child: subtitle ?? const SizedBox(),
    );

    Action<T> callback<T extends Intent>(VoidCallback run) => CallbackAction<T>(
      onInvoke: (_) {
        run();

        return null;
      },
    );

    return Actions(
      actions: {
        if (onDecrease != null)
          DecreaseIntent: callback<DecreaseIntent>(onDecrease!),
        if (onIncrease != null)
          IncreaseIntent: callback<IncreaseIntent>(onIncrease!),
        if (onSecondary != null)
          SecondaryActionIntent: callback<SecondaryActionIntent>(onSecondary!),
      },
      child: InkWell(
        focusNode: focusNode,
        canRequestFocus: enabled,
        onTap: enabled ? (onTap ?? () {}) : null,
        child: FocusTraversalGroup(
          descendantsAreTraversable: false,
          child: LayoutBuilder(
            builder: (_, constraints) {
              final narrow = constraints.maxWidth < 600;
              final column = adaptive && narrow;

              final titles = [
                if (title != null) wrappedTitle,
                if (subtitle != null) wrappedSubtitle,
              ];

              final wrappedTitles = ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * 2 / 3,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: titles,
                ),
              );

              final wrappedChild = SizedBox(
                height: 70,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: column
                        ? constraints.maxWidth
                        : constraints.maxWidth * 2 / 3,
                  ),
                  child: child,
                ),
              );

              final children = [if (title != null) wrappedTitles, wrappedChild];

              return ConstrainedBox(
                constraints: BoxConstraints(minHeight: column ? 100.0 : 70.0),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: column
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: children,
                        )
                      : Row(
                          mainAxisAlignment: title != null
                              ? MainAxisAlignment.spaceBetween
                              : MainAxisAlignment.center,
                          children: children,
                        ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class const SwitchSettingsTile({
  required final Widget title,
  required final bool value,
  required final ValueChanged<bool> onChanged,
  final Widget? subtitle,
  final bool enabled = true,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      title: title,
      subtitle: subtitle,
      enabled: enabled,
      onTap: () => onChanged(!value),
      child: Switch(value: value, onChanged: enabled ? onChanged : null),
    );
  }
}

class const IconButtonSettingsTile({
  required final Widget title,
  required final IconData icon,
  required final VoidCallback onPressed,
  final Color? color,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      title: title,
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Icon(icon, size: 32, color: color),
      ),
    );
  }
}

class const ButtonSettingsTile({
  required final Widget title,
  required final VoidCallback? onPressed,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: NesdButton(onPressed: onPressed, child: title),
      ),
    );
  }
}

class const SliderSettingsTile({
  required final double value,
  required final String displayValue,
  required final double step,
  final String? label,
  final GestureTapCallback? onTap,
  final ValueChanged<double>? onChanged,
  final ValueChanged<double>? onChangeStart,
  final ValueChanged<double>? onChangeEnd,
  final double min = 0.0,
  final double max = 1.0,
  final bool enabled = true,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    void stepBy(double delta) {
      final next = (value + delta).clamp(min, max);

      if (next != value) {
        onChanged?.call(next);
      }
    }

    return SettingsTile(
      enabled: enabled,
      adaptive: true,
      title: label != null ? Text(label!) : null,
      onTap: onTap,
      onSecondary: onTap,
      onDecrease: enabled ? () => stepBy(-step) : null,
      onIncrease: enabled ? () => stepBy(step) : null,
      child: LayoutBuilder(
        builder: (_, constraints) => SizedBox(
          width: constraints.maxWidth,
          child: Row(
            children: [
              Expanded(
                child: Slider(
                  value: value,
                  min: min,
                  max: max,
                  onChanged: enabled ? onChanged : null,
                  onChangeStart: enabled ? onChangeStart : null,
                  onChangeEnd: enabled ? onChangeEnd : null,
                  label: label,
                ),
              ),
              SizedBox(width: 50, child: Text(displayValue)),
            ],
          ),
        ),
      ),
    );
  }
}
