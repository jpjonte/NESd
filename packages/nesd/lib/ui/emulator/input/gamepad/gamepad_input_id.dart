import 'package:gamepads/gamepads.dart';
import 'package:nesd/ui/settings/controls/gamepad_input.dart';

/// Builds the stable input id stored in bindings for a normalized
/// button.
String buttonInputId(GamepadButton button) => 'button_${button.name}';

/// Builds the stable input id stored in bindings for a normalized
/// axis.
String axisInputId(GamepadAxis axis) => 'axis_${axis.name}';

/// Human-readable label for a normalized button.
String buttonLabel(GamepadButton button) => switch (button) {
  .a => 'A',
  .b => 'B',
  .x => 'X',
  .y => 'Y',
  .leftBumper => 'LB',
  .rightBumper => 'RB',
  .leftTrigger => 'LT',
  .rightTrigger => 'RT',
  .back => 'Back',
  .start => 'Start',
  .home => 'Home',
  .leftStick => 'L3',
  .rightStick => 'R3',
  .dpadUp => 'D-Pad Up',
  .dpadDown => 'D-Pad Down',
  .dpadLeft => 'D-Pad Left',
  .dpadRight => 'D-Pad Right',
  .touchpad => 'Touchpad',
};

/// Human-readable label for a normalized axis.
String axisLabel(GamepadAxis axis) => switch (axis) {
  .leftStickX => 'Left Stick X',
  .leftStickY => 'Left Stick Y',
  .rightStickX => 'Right Stick X',
  .rightStickY => 'Right Stick Y',
  .leftTrigger => 'Left Trigger',
  .rightTrigger => 'Right Trigger',
};

GamepadInput gamepadButtonInput(GamepadButton button) => GamepadInput(
  id: buttonInputId(button),
  direction: 1,
  label: buttonLabel(button),
);

GamepadInput gamepadAxisInput(GamepadAxis axis, int direction) => GamepadInput(
  id: axisInputId(axis),
  direction: direction,
  label: axisLabel(axis),
);
