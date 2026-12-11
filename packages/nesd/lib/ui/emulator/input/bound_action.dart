import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:nesd/ui/emulator/input/input_action.dart';
import 'package:nesd/ui/settings/controls/binding.dart';

@immutable
class const BoundAction({
  required final int priority,
  required final InputAction action,
  required final BindingType bindingType,
  final Set<LogicalKeyboardKey> keys = const {},
}) {
  @override
  bool operator ==(Object other) =>
      other is BoundAction && other.action == action;

  @override
  int get hashCode => action.hashCode;
}
