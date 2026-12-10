import 'package:flutter/foundation.dart';
import 'package:nesd/ui/emulator/input/gamepad/gamepad_device_key.dart';

@immutable
class const GamepadInputEvent({
  required final String gamepadId,
  required final String gamepadName,
  required final String inputId,
  required final double value,
  required final String label,
  final int? vendorId,
  final int? productId,
}) {
  GamepadDeviceKey get deviceKey => GamepadDeviceKey(
    name: gamepadName,
    vendorId: vendorId,
    productId: productId,
  );
}
