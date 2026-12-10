import 'package:flutter/services.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gamepads/gamepads.dart';
import 'package:nesd/ui/emulator/input/gamepad/gamepad_input_id.dart';
import 'package:nesd/ui/emulator/input/input_action.dart';
import 'package:nesd/ui/settings/controls/binding.dart';
import 'package:nesd/ui/settings/controls/gamepad_input.dart';

part 'input_combination.freezed.dart';
part 'input_combination.g.dart';

Binding _gamepadButton(
  InputAction action,
  GamepadButton button, {
  required int slot,
  BindingType type = BindingType.hold,
}) => Binding(
  index: 1,
  action: action,
  input: .gamepad(slot: slot, inputs: {gamepadButtonInput(button)}),
  type: type,
);

Binding _gamepadAxis(
  InputAction action,
  GamepadAxis axis,
  int direction, {
  required int slot,
}) => Binding(
  index: 2,
  action: action,
  input: .gamepad(slot: slot, inputs: {gamepadAxisInput(axis, direction)}),
);

List<Binding> _controllerGamepadDefaults({
  required int slot,
  required InputAction up,
  required InputAction down,
  required InputAction left,
  required InputAction right,
  required InputAction a,
  required InputAction b,
  required InputAction turboA,
  required InputAction turboB,
  required InputAction start,
  required InputAction select,
}) => [
  _gamepadButton(up, .dpadUp, slot: slot),
  _gamepadButton(down, .dpadDown, slot: slot),
  _gamepadButton(left, .dpadLeft, slot: slot),
  _gamepadButton(right, .dpadRight, slot: slot),
  _gamepadButton(b, .a, slot: slot),
  _gamepadButton(a, .b, slot: slot),
  _gamepadButton(turboB, .x, slot: slot),
  _gamepadButton(turboA, .y, slot: slot),
  _gamepadButton(start, .start, slot: slot),
  _gamepadButton(select, .back, slot: slot),
  _gamepadAxis(up, .leftStickY, 1, slot: slot),
  _gamepadAxis(down, .leftStickY, -1, slot: slot),
  _gamepadAxis(left, .leftStickX, -1, slot: slot),
  _gamepadAxis(right, .leftStickX, 1, slot: slot),
];

final defaultMenuGamepadBindings = [
  _gamepadButton(inputLeft, .dpadLeft, slot: 0),
  _gamepadButton(inputRight, .dpadRight, slot: 0),
  _gamepadButton(secondaryAction, .x, slot: 0),
  defaultSortGamepadBinding,
];

final defaultSortKeyboardBinding = Binding(
  index: 0,
  action: sort,
  input: .keyboard({.keyS}),
);

final defaultSortGamepadBinding = _gamepadButton(sort, .y, slot: 0);

final defaultSortBindings = [
  defaultSortKeyboardBinding,
  defaultSortGamepadBinding,
];

final defaultGamepadBindings = [
  ..._controllerGamepadDefaults(
    slot: 0,
    up: controller1Up,
    down: controller1Down,
    left: controller1Left,
    right: controller1Right,
    a: controller1A,
    b: controller1B,
    turboA: controller1TurboA,
    turboB: controller1TurboB,
    start: controller1Start,
    select: controller1Select,
  ),
  ..._controllerGamepadDefaults(
    slot: 1,
    up: controller2Up,
    down: controller2Down,
    left: controller2Left,
    right: controller2Right,
    a: controller2A,
    b: controller2B,
    turboA: controller2TurboA,
    turboB: controller2TurboB,
    start: controller2Start,
    select: controller2Select,
  ),
  _gamepadButton(openMenu, .leftStick, slot: 0),
  _gamepadButton(fastForward, .rightBumper, slot: 0),
  _gamepadButton(rewind, .leftBumper, slot: 0),
  _gamepadButton(confirm, .a, slot: 0),
  _gamepadButton(cancel, .b, slot: 0),
  _gamepadButton(previousInput, .dpadUp, slot: 0),
  _gamepadButton(nextInput, .dpadDown, slot: 0),
  _gamepadButton(previousTab, .leftBumper, slot: 0),
  _gamepadButton(nextTab, .rightBumper, slot: 0),
  ...defaultMenuGamepadBindings,
];

final defaultScreenshotBinding = Binding(
  index: 0,
  action: screenshot,
  input: .keyboard({.f12}),
);

final defaultBindings = [
  Binding(index: 0, action: controller1Up, input: .keyboard({.arrowUp})),
  Binding(index: 0, action: controller1Down, input: .keyboard({.arrowDown})),
  Binding(index: 0, action: controller1Left, input: .keyboard({.arrowLeft})),
  Binding(index: 0, action: controller1Right, input: .keyboard({.arrowRight})),
  Binding(index: 0, action: controller1Start, input: .keyboard({.enter})),
  Binding(index: 0, action: controller1Select, input: .keyboard({.shift})),
  Binding(index: 0, action: controller1A, input: .keyboard({.keyZ})),
  Binding(index: 0, action: controller1B, input: .keyboard({.keyX})),
  Binding(index: 0, action: loadState0, input: .keyboard({.digit0})),
  Binding(index: 0, action: loadState1, input: .keyboard({.digit1})),
  Binding(index: 0, action: saveState1, input: .keyboard({.digit1, .shift})),
  Binding(index: 0, action: loadState2, input: .keyboard({.digit2})),
  Binding(index: 0, action: saveState2, input: .keyboard({.digit2, .shift})),
  Binding(index: 0, action: loadState3, input: .keyboard({.digit3})),
  Binding(index: 0, action: saveState3, input: .keyboard({.digit3, .shift})),
  Binding(index: 0, action: loadState4, input: .keyboard({.digit4})),
  Binding(index: 0, action: saveState4, input: .keyboard({.digit4, .shift})),
  Binding(index: 0, action: loadState5, input: .keyboard({.digit5})),
  Binding(index: 0, action: saveState5, input: .keyboard({.digit5, .shift})),
  Binding(index: 0, action: loadState6, input: .keyboard({.digit6})),
  Binding(index: 0, action: saveState6, input: .keyboard({.digit6, .shift})),
  Binding(index: 0, action: loadState7, input: .keyboard({.digit7})),
  Binding(index: 0, action: saveState7, input: .keyboard({.digit7, .shift})),
  Binding(index: 0, action: loadState8, input: .keyboard({.digit8})),
  Binding(index: 0, action: saveState8, input: .keyboard({.digit8, .shift})),
  Binding(index: 0, action: loadState9, input: .keyboard({.digit9})),
  Binding(index: 0, action: saveState9, input: .keyboard({.digit9, .shift})),
  Binding(index: 0, action: pause, input: .keyboard({.space}), type: .toggle),
  Binding(index: 0, action: fastForward, input: .keyboard({.tab})),
  Binding(index: 0, action: rewind, input: .keyboard({.backspace})),
  Binding(
    index: 0,
    action: rewindTimeline,
    input: .keyboard({.shift, .backspace}),
  ),
  defaultScreenshotBinding,
  Binding(index: 0, action: openMenu, input: .keyboard({.escape})),
  Binding(index: 0, action: previousInput, input: .keyboard({.arrowUp})),
  Binding(index: 0, action: nextInput, input: .keyboard({.arrowDown})),
  Binding(index: 0, action: inputLeft, input: .keyboard({.arrowLeft})),
  Binding(index: 0, action: inputRight, input: .keyboard({.arrowRight})),
  Binding(index: 0, action: confirm, input: .keyboard({.enter})),
  Binding(index: 0, action: secondaryAction, input: .keyboard({.shift})),
  defaultSortKeyboardBinding,
  Binding(index: 0, action: cancel, input: .keyboard({.backspace})),
  Binding(index: 0, action: previousTab, input: .keyboard({.shift, .tab})),
  Binding(index: 0, action: nextTab, input: .keyboard({.tab})),
  ...defaultGamepadBindings,
];

Set<LogicalKeyboardKey> keysFromJson(List<dynamic> json) {
  final keys = json.cast<int>();

  return keys
      .map((keyId) => LogicalKeyboardKey.findKeyByKeyId(keyId))
      .where((k) => k != null)
      .cast<LogicalKeyboardKey>()
      .toSet();
}

List<int> keysToJson(Set<LogicalKeyboardKey> keys) {
  return keys.map((key) => key.keyId).toList();
}

@Freezed(unionKey: 'type', fallbackUnion: 'keyboard')
sealed class const InputCombination._() with _$InputCombination {
  const factory keyboard(
    @JsonKey(fromJson: keysFromJson, toJson: keysToJson)
    Set<LogicalKeyboardKey> keys,
  ) = KeyboardInputCombination;

  const factory gamepad({
    required int slot,
    required Set<GamepadInput> inputs,
  }) = GamepadInputCombination;

  String get label => switch (this) {
    final KeyboardInputCombination input => _keyboardLabel(input),
    final GamepadInputCombination input => _gamepadLabel(input),
  };

  static String _keyboardLabel(KeyboardInputCombination input) => input
      .sortedKeys
      .map((key) => key.keyLabel == ' ' ? 'Space' : key.keyLabel)
      .join(' + ');

  static String _gamepadLabel(GamepadInputCombination input) {
    final buttons = input.inputs.map((button) => button.label ?? button.id);

    return 'Gamepad ${input.slot + 1}\n${buttons.join(' + ')}';
  }

  factory fromJson(Map<String, dynamic> json) =>
      _$InputCombinationFromJson(json);
}

extension KeyboardInputCombinationKeys on KeyboardInputCombination {
  List<LogicalKeyboardKey> get sortedKeys =>
      keys.toList()..sort((a, b) => b.keyId - a.keyId);
}
