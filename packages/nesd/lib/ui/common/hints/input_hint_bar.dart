import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/emulator/input/input_action.dart';
import 'package:nesd/ui/emulator/input/input_hint_resolver.dart';
import 'package:nesd/ui/emulator/input/input_method.dart';
import 'package:nesd/ui/settings/controls/input_combination.dart';

const _borderRadius = BorderRadius.all(Radius.circular(6));
const _padding = EdgeInsets.symmetric(horizontal: 10, vertical: 4);
const _minHeight = 32.0;
const _touchMinHeight = 44.0;
const _iconSize = 16.0;
const _spacing = 12.0;
const _runSpacing = 6.0;
const _fontSize = 11.0;

const _capBorderRadius = BorderRadius.all(Radius.circular(4));
const _capPadding = EdgeInsets.symmetric(horizontal: 6, vertical: 1);
const _capSpacing = 3.0;
const _bindingSpacing = 4.0;

@immutable
class const InputHint({
  required final String label,
  final List<InputAction> actions = const [],
  final IconData? icon,
  final VoidCallback? onPressed,
});

const navigateHint = InputHint(
  actions: [inputUp, previousInput, inputDown, nextInput],
  label: 'Navigate',
);

const selectHint = InputHint(actions: [confirm], label: 'Select');

const backHint = InputHint(actions: [cancel], label: 'Back');

class const InputHintBar({
  required final List<InputHint> hints,
  final Color? color,
  final EdgeInsets padding = EdgeInsets.zero,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resolver = ref.watch(inputHintResolverProvider);

    final chips = [for (final hint in hints) ?_chip(hint, resolver)];

    if (chips.isEmpty) {
      return const SizedBox.shrink();
    }

    return _HintPaletteScope(
      palette: _HintPalette(color ?? Theme.of(context).colorScheme.onSurface),
      child: Padding(
        padding: padding,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: _spacing,
          runSpacing: _runSpacing,
          children: chips,
        ),
      ),
    );
  }

  Widget? _chip(InputHint hint, InputHintResolver resolver) {
    if (resolver.method == InputMethod.touch) {
      if (hint.onPressed == null) {
        return null;
      }

      return _HintChip(
        prompt: hint.icon == null ? null : _HintIcon(hint.icon!),
        label: hint.label,
        minHeight: _touchMinHeight,
        onPressed: hint.onPressed,
      );
    }

    final bindings = {...hint.actions.map(resolver.bindingFor).nonNulls};

    if (hint.actions.isNotEmpty && bindings.isEmpty) {
      return null;
    }

    return _HintChip(
      prompt: bindings.isEmpty ? null : _BindingPrompt(bindings.toList()),
      label: hint.label,
      onPressed: hint.onPressed,
    );
  }
}

String keyCapLabel(LogicalKeyboardKey key) => switch (key) {
  LogicalKeyboardKey.arrowLeft => '←',
  LogicalKeyboardKey.arrowRight => '→',
  LogicalKeyboardKey.arrowUp => '↑',
  LogicalKeyboardKey.arrowDown => '↓',
  LogicalKeyboardKey.escape => 'Esc',
  LogicalKeyboardKey.space => 'Space',
  LogicalKeyboardKey.control ||
  LogicalKeyboardKey.controlLeft ||
  LogicalKeyboardKey.controlRight => 'Ctrl',
  LogicalKeyboardKey.shift ||
  LogicalKeyboardKey.shiftLeft ||
  LogicalKeyboardKey.shiftRight => 'Shift',
  LogicalKeyboardKey.alt ||
  LogicalKeyboardKey.altLeft ||
  LogicalKeyboardKey.altRight => 'Alt',
  LogicalKeyboardKey.meta ||
  LogicalKeyboardKey.metaLeft ||
  LogicalKeyboardKey.metaRight => _metaLabel(),
  _ => key.keyLabel,
};

String _metaLabel() => switch (defaultTargetPlatform) {
  TargetPlatform.macOS => 'Cmd',
  TargetPlatform.windows => 'Win',
  _ => 'Meta',
};

@immutable
// Can't be const: the field initializers call non-const methods.
// ignore: prefer_const_constructors_in_immutables
class _HintPalette(Color base) {
  final Color text = base;
  final Color label = base.withAlpha(0xb3);
  final Color fill = base.withAlpha(0x1f);
  final Color capFill = base.withAlpha(0x1a);
  final Color capBorder = base.withAlpha(0x61);
}

class const _HintPaletteScope({
  required final _HintPalette palette,
  required super.child,
}) extends InheritedWidget {
  static _HintPalette of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HintPaletteScope>()!.palette;

  @override
  bool updateShouldNotify(_HintPaletteScope oldWidget) =>
      palette.text != oldWidget.palette.text;
}

class const _HintChip({
  required final Widget? prompt,
  required final String label,
  final double minHeight = _minHeight,
  final VoidCallback? onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final palette = _HintPaletteScope.of(context);

    return Material(
      color: palette.fill,
      borderRadius: _borderRadius,
      child: InkWell(
        onTap: onPressed,
        borderRadius: _borderRadius,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: _padding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (prompt case final prompt?) ...[
                  prompt,
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(color: palette.label, fontSize: _fontSize),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class const _HintIcon(final IconData icon) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      color: _HintPaletteScope.of(context).text,
      size: _iconSize,
    );
  }
}

class const _BindingPrompt(final List<InputCombination> bindings)
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _bindingSpacing,
      children: [for (final binding in bindings) _Caps(_capLabels(binding))],
    );
  }

  static List<String> _capLabels(InputCombination binding) => switch (binding) {
    KeyboardInputCombination() => binding.sortedKeys.map(keyCapLabel).toList(),
    GamepadInputCombination(:final inputs) => [
      for (final input in inputs) input.label ?? input.id,
    ],
  };
}

class const _Caps(final List<String> labels) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _capSpacing,
      children: [
        for (final (i, label) in labels.indexed) ...[
          if (i > 0) const _CapText('+'),
          _Cap(label),
        ],
      ],
    );
  }
}

class const _Cap(final String label) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final palette = _HintPaletteScope.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.capFill,
        border: Border.fromBorderSide(BorderSide(color: palette.capBorder)),
        borderRadius: _capBorderRadius,
      ),
      child: Padding(padding: _capPadding, child: _CapText(label)),
    );
  }
}

class const _CapText(final String text) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: _HintPaletteScope.of(context).text,
        fontSize: _fontSize,
        fontVariations: const [FontVariation.weight(700)],
      ),
    );
  }
}
