class DmaSettings.fromRegister(int value, {bool skipFirstByte = false}) {
  final bool toPpuData = (value & 0x01) != 0;

  final int start = (value & 0xf0) + (skipFirstByte ? 1 : 0);

  final int end = ((value & 0xf0) & ~(_lengthOf(value) - 1)) + _lengthOf(value);

  static int _lengthOf(int value) {
    return switch ((value >> 1) & 0x07) {
      4 => 16,
      5 => 32,
      6 => 64,
      7 => 128,
      _ => 256,
    };
  }
}
