import 'package:gamepads/gamepads.dart';
import 'package:nesd/ui/emulator/input/gamepad/gamepad_input_id.dart';
import 'package:nesd/ui/settings/controls/binding.dart';
import 'package:nesd/ui/settings/controls/gamepad_input.dart';
import 'package:nesd/ui/settings/controls/input_combination.dart';

Bindings migrateGamepadBindings(Bindings bindings) {
  return [
    for (final binding in bindings)
      if (binding.input case final GamepadInputCombination gamepad)
        binding.copyWith(
          input: gamepad.copyWith(
            inputs: {
              for (final input in gamepad.inputs) migrateGamepadInput(input),
            },
          ),
        )
      else
        binding,
  ];
}

GamepadInput migrateGamepadInput(GamepadInput input) {
  return _migrateButtonId(input) ??
      _migrateAxisId(input) ??
      _migrateHat(input) ??
      _migrateMacos(input) ??
      input;
}

GamepadInput? _migrateButtonId(GamepadInput input) {
  final button = _buttonIds[input.id];

  return button == null ? null : gamepadButtonInput(button);
}

GamepadInput? _migrateAxisId(GamepadInput input) {
  final axis = _axisIds[input.id];

  if (axis == null) {
    return null;
  }

  final (target, :flip) = axis;

  return gamepadAxisInput(target, flip ? -input.direction : input.direction);
}

GamepadInput? _migrateHat(GamepadInput input) {
  final button = switch ((input.id, input.direction)) {
    ('analog_AXIS_HAT_X' || 'analog_pov_x' || 'analog_6', < 0) =>
      GamepadButton.dpadLeft,
    ('analog_AXIS_HAT_X' || 'analog_pov_x' || 'analog_6', _) =>
      GamepadButton.dpadRight,
    ('analog_AXIS_HAT_Y' || 'analog_7', < 0) => GamepadButton.dpadUp,
    ('analog_AXIS_HAT_Y' || 'analog_7', _) => GamepadButton.dpadDown,
    // The fork mapped Windows JOY_POVFORWARD (up) to +1.
    ('analog_pov_y', > 0) => GamepadButton.dpadUp,
    ('analog_pov_y', _) => GamepadButton.dpadDown,
    _ => null,
  };

  return button == null ? null : gamepadButtonInput(button);
}

GamepadInput? _migrateMacos(GamepadInput input) {
  if (input.id.startsWith('analog_')) {
    final key = input.id.substring('analog_'.length);

    return _macosDpad(key, input.direction) ??
        _macosTrigger(key) ??
        _macosStickClick(key) ??
        _macosStick(key, input.direction);
  }

  if (input.id.startsWith('button_')) {
    final key = input.id.substring('button_'.length);

    return _macosDpad(key, input.direction) ?? _macosButton(key);
  }

  return null;
}

GamepadInput? _macosDpad(String key, int direction) {
  if (!key.contains('dpad')) {
    return null;
  }

  final button = switch (key) {
    _ when key.endsWith('xAxis') =>
      direction < 0 ? GamepadButton.dpadLeft : GamepadButton.dpadRight,
    _ when key.endsWith('yAxis') =>
      direction > 0 ? GamepadButton.dpadUp : GamepadButton.dpadDown,
    _ when key.contains('up') => GamepadButton.dpadUp,
    _ when key.contains('down') => GamepadButton.dpadDown,
    _ when key.contains('left') => GamepadButton.dpadLeft,
    _ when key.contains('right') => GamepadButton.dpadRight,
    _ => null,
  };

  return button == null ? null : gamepadButtonInput(button);
}

GamepadInput? _macosTrigger(String key) {
  final axis = switch (key) {
    _
        when key.contains('l2.rectangle') ||
            key.contains('lt.rectangle') ||
            key.contains('zl.rectangle') =>
      GamepadAxis.leftTrigger,
    _
        when key.contains('r2.rectangle') ||
            key.contains('rt.rectangle') ||
            key.contains('zr.rectangle') =>
      GamepadAxis.rightTrigger,
    _ => null,
  };

  return axis == null ? null : gamepadAxisInput(axis, 1);
}

GamepadInput? _macosStickClick(String key) {
  final button = switch (key) {
    _
        when key.contains('l.joystick.press') ||
            key.contains('l.joystick.down') =>
      GamepadButton.leftStick,
    _
        when key.contains('r.joystick.press') ||
            key.contains('r.joystick.down') =>
      GamepadButton.rightStick,
    _ => null,
  };

  return button == null ? null : gamepadButtonInput(button);
}

GamepadInput? _macosStick(String key, int direction) {
  if (!key.contains('joystick')) {
    return null;
  }

  final left = key.startsWith('l.');

  final (GamepadAxis? axis, int newDirection) = switch (key) {
    _ when key.endsWith('xAxis') => (_stickX(left), direction),
    _ when key.endsWith('yAxis') => (_stickY(left), direction),
    _ when key.contains('.up') => (_stickY(left), 1),
    _ when key.contains('.down') => (_stickY(left), -1),
    _ when key.contains('.left') => (_stickX(left), -1),
    _ when key.contains('.right') => (_stickX(left), 1),
    _ => (null, 0),
  };

  return axis == null ? null : gamepadAxisInput(axis, newDirection);
}

GamepadAxis _stickX(bool left) => left ? .leftStickX : .rightStickX;

GamepadAxis _stickY(bool left) => left ? .leftStickY : .rightStickY;

GamepadInput? _macosButton(String key) {
  GamepadButton? best;
  var bestLength = 0;

  // Longest match wins so 'b.circle' cannot shadow 'rb.circle'.
  for (final MapEntry(key: pattern, value: button)
      in _macosButtonPatterns.entries) {
    if (pattern.length > bestLength && key.contains(pattern)) {
      best = button;
      bestLength = pattern.length;
    }
  }

  return best == null ? null : gamepadButtonInput(best);
}

const _buttonIds = <String, GamepadButton>{
  // Android KeyEvent.keyCodeToString names.
  'button_KEYCODE_BUTTON_A': .a,
  'button_KEYCODE_BUTTON_B': .b,
  'button_KEYCODE_BUTTON_X': .x,
  'button_KEYCODE_BUTTON_Y': .y,
  'button_KEYCODE_BUTTON_L1': .leftBumper,
  'button_KEYCODE_BUTTON_R1': .rightBumper,
  'button_KEYCODE_BUTTON_L2': .leftTrigger,
  'button_KEYCODE_BUTTON_R2': .rightTrigger,
  'button_KEYCODE_BUTTON_SELECT': .back,
  'button_KEYCODE_BUTTON_START': .start,
  'button_KEYCODE_BUTTON_MODE': .home,
  'button_KEYCODE_BUTTON_THUMBL': .leftStick,
  'button_KEYCODE_BUTTON_THUMBR': .rightStick,
  'button_KEYCODE_DPAD_UP': .dpadUp,
  'button_KEYCODE_DPAD_DOWN': .dpadDown,
  'button_KEYCODE_DPAD_LEFT': .dpadLeft,
  'button_KEYCODE_DPAD_RIGHT': .dpadRight,
  // Linux joystick button numbers, Xbox-like default layout (matches
  // upstream's fallback for controllers without an SDL DB entry).
  'button_0': .a,
  'button_1': .b,
  'button_2': .x,
  'button_3': .y,
  'button_4': .leftBumper,
  'button_5': .rightBumper,
  'button_6': .back,
  'button_7': .start,
  'button_8': .home,
  'button_9': .leftStick,
  'button_10': .rightStick,
};

const _axisIds = <String, (GamepadAxis, {bool flip})>{
  // Android MotionEvent.axisToString names. Vertical axes flip because
  // Android reports up as negative while normalized up is positive.
  'analog_AXIS_X': (.leftStickX, flip: false),
  'analog_AXIS_Y': (.leftStickY, flip: true),
  'analog_AXIS_Z': (.rightStickX, flip: false),
  'analog_AXIS_RZ': (.rightStickY, flip: true),
  'analog_AXIS_LTRIGGER': (.leftTrigger, flip: false),
  'analog_AXIS_RTRIGGER': (.rightTrigger, flip: false),
  'analog_AXIS_BRAKE': (.leftTrigger, flip: false),
  'analog_AXIS_GAS': (.rightTrigger, flip: false),
  // Windows legacy joystick API (pre-GameInput).
  'analog_dwXpos': (.leftStickX, flip: false),
  'analog_dwYpos': (.leftStickY, flip: false),
  // Linux joystick axis numbers, Xbox-like default layout. Vertical
  // axes flip because the kernel reports down as positive.
  'analog_0': (.leftStickX, flip: false),
  'analog_1': (.leftStickY, flip: true),
  'analog_2': (.leftTrigger, flip: false),
  'analog_3': (.rightStickX, flip: false),
  'analog_4': (.rightStickY, flip: true),
  'analog_5': (.rightTrigger, flip: false),
};

const _macosButtonPatterns = <String, GamepadButton>{
  'a.circle': .a,
  'b.circle': .b,
  'x.circle': .x,
  'y.circle': .y,
  'xmark.circle': .a,
  'circle.circle': .b,
  'square.circle': .x,
  'triangle.circle': .y,
  'l1.rectangle': .leftBumper,
  'r1.rectangle': .rightBumper,
  'lb.rectangle': .leftBumper,
  'rb.rectangle': .rightBumper,
  'l.rectangle.roundedbottom': .leftBumper,
  'r.rectangle.roundedbottom': .rightBumper,
  'l2.rectangle': .leftTrigger,
  'r2.rectangle': .rightTrigger,
  'lt.rectangle': .leftTrigger,
  'rt.rectangle': .rightTrigger,
  'zl.rectangle': .leftTrigger,
  'zr.rectangle': .rightTrigger,
  'line.3.horizontal': .start,
  'line.horizontal.3': .start,
  'plus.circle': .start,
  'capsule.portrait': .back,
  'minus.circle': .back,
  'rectangle.fill.on.rectangle.fill': .back,
  'square.and.arrow.up': .back,
  'house': .home,
  'l.joystick.press': .leftStick,
  'r.joystick.press': .rightStick,
  'l.joystick.down': .leftStick,
  'r.joystick.down': .rightStick,
};
