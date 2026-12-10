import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';

class const DMCChannelState({
  required final bool enabled,
  required final bool irqEnabled,
  required final bool interrupt,
  required final bool loop,
  required final bool silence,
  required final int buffer,
  required final int rate,
  required final int bitsRemaining,
  required final int shiftRegister,
  required final int timer,
  required final int reloadPeriod,
  required final int level,
  required final int sampleAddress,
  required final int sampleLength,
  required final int address,
  required final int currentLength,
  required final bool sampleLoaded,
  required final bool startDma,
}) {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => DMCChannelState._read(reader, wide: false, hasReloadPeriod: false),
      1 => DMCChannelState._read(reader, wide: true, hasReloadPeriod: false),
      2 => DMCChannelState._read(reader, wide: true, hasReloadPeriod: true),
      _ => throw InvalidSerializationVersion('DMCChannelState', version),
    };
  }

  factory _read(
    PayloadReader reader, {
    required bool wide,
    required bool hasReloadPeriod,
  }) {
    final enabled = reader.get(boolean);
    final irqEnabled = reader.get(boolean);
    final interrupt = reader.get(boolean);
    final loop = reader.get(boolean);
    final silence = reader.get(boolean);
    final buffer = reader.get(uint8);
    final rate = wide ? reader.get(uint16) : reader.get(uint8);
    final bitsRemaining = reader.get(uint8);
    final shiftRegister = reader.get(uint8);
    final timer = wide ? reader.get(uint16) : reader.get(uint8);
    final level = reader.get(uint8);
    final sampleAddress = reader.get(uint16);
    final sampleLength = reader.get(uint16);
    final address = reader.get(uint16);
    final currentLength = reader.get(uint16);
    final sampleLoaded = reader.get(boolean);
    final startDma = reader.get(boolean);
    final reloadPeriod = hasReloadPeriod ? reader.get(uint16) : rate;

    return DMCChannelState(
      enabled: enabled,
      irqEnabled: irqEnabled,
      interrupt: interrupt,
      loop: loop,
      silence: silence,
      buffer: buffer,
      rate: rate,
      bitsRemaining: bitsRemaining,
      shiftRegister: shiftRegister,
      timer: timer,
      reloadPeriod: reloadPeriod,
      level: level,
      sampleAddress: sampleAddress,
      sampleLength: sampleLength,
      address: address,
      currentLength: currentLength,
      sampleLoaded: sampleLoaded,
      startDma: startDma,
    );
  }

  void serialize(PayloadWriter writer) {
    writer
      ..set(uint8, 2) // version
      ..set(boolean, enabled)
      ..set(boolean, irqEnabled)
      ..set(boolean, interrupt)
      ..set(boolean, loop)
      ..set(boolean, silence)
      ..set(uint8, buffer)
      ..set(uint16, rate)
      ..set(uint8, bitsRemaining)
      ..set(uint8, shiftRegister)
      ..set(uint16, timer)
      ..set(uint8, level)
      ..set(uint16, sampleAddress)
      ..set(uint16, sampleLength)
      ..set(uint16, address)
      ..set(uint16, currentLength)
      ..set(boolean, sampleLoaded)
      ..set(boolean, startDma)
      ..set(uint16, reloadPeriod);
  }
}
