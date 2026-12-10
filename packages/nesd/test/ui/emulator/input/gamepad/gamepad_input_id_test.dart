import 'package:flutter_test/flutter_test.dart';
import 'package:nesd/ui/emulator/input/gamepad/gamepad_input_id.dart';

void main() {
  test('builds ids from enum names', () {
    expect(buttonInputId(.a), 'button_a');
    expect(buttonInputId(.dpadUp), 'button_dpadUp');
    expect(axisInputId(.leftStickX), 'axis_leftStickX');
  });

  test('derives human-readable labels', () {
    expect(buttonLabel(.a), 'A');
    expect(buttonLabel(.dpadUp), 'D-Pad Up');
    expect(buttonLabel(.leftBumper), 'LB');
    expect(axisLabel(.leftStickX), 'Left Stick X');
    expect(axisLabel(.rightTrigger), 'Right Trigger');
  });
}
