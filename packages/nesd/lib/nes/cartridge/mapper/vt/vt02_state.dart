import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/cartridge/mapper/mapper_state.dart';
import 'package:nesd/nes/serialization/nesd_uint64.dart';

class const VT02State({
  required super.id,
  required final int bank1,
  required final int timerPreload,
  required final int decodeControl,
  required final int scrollSelect,
  required final Uint8List programBanks,
  required final int bankControl,
  required final int ioControl,
  required final int ioData01,
  required final int ioData23,
  required final int rs232TimerLow,
  required final int rs232TimerHigh,
  required final int rs232Control,
  required final int rs232TxData,
  required final int dmaControl,
  required final int xop2,
  required final int extendedControl1,
  required final int extendedControl2,
  required final Uint8List videoBanks,
  required final int videoBank1,
  required final int videoBank0Select,
  required final int timerCounter,
  required final bool timerRunning,
  required final bool timerEnabled,
  required final int a12LowStart,
  required final int lastScanline,
  required final int? opcodeControl,
}) extends MapperState {
  factory deserialize(PayloadReader reader, int id) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => VT02State._version0(reader, id),
      1 => VT02State._version1(reader, id),
      _ => throw InvalidSerializationVersion('VT02', version),
    };
  }

  factory _version0(PayloadReader reader, int id) =>
      VT02State._fields(reader, id, opcodeControl: () => null);

  factory _version1(PayloadReader reader, int id) =>
      VT02State._fields(reader, id, opcodeControl: () => reader.get(uint8));

  factory _fields(
    PayloadReader reader,
    int id, {
    required int? Function() opcodeControl,
  }) {
    return VT02State(
      id: id,
      bank1: reader.get(uint8),
      timerPreload: reader.get(uint8),
      decodeControl: reader.get(uint8),
      scrollSelect: reader.get(uint8),
      programBanks: Uint8List.fromList(reader.get(list(uint8))),
      bankControl: reader.get(uint8),
      ioControl: reader.get(uint8),
      ioData01: reader.get(uint8),
      ioData23: reader.get(uint8),
      rs232TimerLow: reader.get(uint8),
      rs232TimerHigh: reader.get(uint8),
      rs232Control: reader.get(uint8),
      rs232TxData: reader.get(uint8),
      dmaControl: reader.get(uint8),
      xop2: reader.get(uint8),
      extendedControl1: reader.get(uint8),
      extendedControl2: reader.get(uint8),
      videoBanks: Uint8List.fromList(reader.get(list(uint8))),
      videoBank1: reader.get(uint8),
      videoBank0Select: reader.get(uint8),
      timerCounter: reader.get(uint8),
      timerRunning: reader.get(boolean),
      timerEnabled: reader.get(boolean),
      a12LowStart: reader.get(nesdUint64),
      lastScanline: reader.get(uint16),
      opcodeControl: opcodeControl(),
    );
  }

  @override
  void serialize(PayloadWriter writer) {
    super.serialize(writer);

    writer
      ..set(uint8, 1) // version
      ..set(uint8, bank1)
      ..set(uint8, timerPreload)
      ..set(uint8, decodeControl)
      ..set(uint8, scrollSelect)
      ..set(list(uint8), programBanks)
      ..set(uint8, bankControl)
      ..set(uint8, ioControl)
      ..set(uint8, ioData01)
      ..set(uint8, ioData23)
      ..set(uint8, rs232TimerLow)
      ..set(uint8, rs232TimerHigh)
      ..set(uint8, rs232Control)
      ..set(uint8, rs232TxData)
      ..set(uint8, dmaControl)
      ..set(uint8, xop2)
      ..set(uint8, extendedControl1)
      ..set(uint8, extendedControl2)
      ..set(list(uint8), videoBanks)
      ..set(uint8, videoBank1)
      ..set(uint8, videoBank0Select)
      ..set(uint8, timerCounter)
      ..set(boolean, timerRunning)
      ..set(boolean, timerEnabled)
      ..set(nesdUint64, a12LowStart)
      ..set(uint16, lastScanline)
      ..set(uint8, opcodeControl ?? 0);
  }
}
