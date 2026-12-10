// register names don't follow dart naming conventions
// ignore_for_file: non_constant_identifier_names

import 'dart:typed_data';

import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/serialization/nesd_uint64.dart';

class const CPUState({
  required final int PC,
  required final int SP,
  required final int A,
  required final int X,
  required final int Y,
  required final int P,
  required final int irq,
  required final bool doIrq,
  required final bool previousDoIrq,
  required final bool nmi,
  required final bool previousNmi,
  required final bool doNmi,
  required final Uint8List ram,
  required final bool oamDma,
  required final bool oamDmaStarted,
  required final int oamDmaOffset,
  required final int oamDmaValue,
  required final bool dmcDma,
  required final int dmcDmaPhase,
  required final int dmcDmaHaltAt,
  required final int oamDmaPage,
  required final int cycles,
  required final int consoleCycles,
  required final List<int> callStack,
  final int openBus = 0,
}) {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => CPUState._version0(reader),
      1 => CPUState._version1(reader),
      2 => CPUState._version2(reader),
      3 => CPUState._version3(reader),
      4 => CPUState._version4(reader),
      5 => CPUState._version5(reader),
      _ => throw InvalidSerializationVersion('CPUState', version),
    };
  }

  factory _version0(PayloadReader reader) {
    return CPUState(
      PC: reader.get(uint16),
      SP: reader.get(uint8),
      A: reader.get(uint8),
      X: reader.get(uint8),
      Y: reader.get(uint8),
      P: reader.get(uint8),
      irq: reader.get(uint8),
      doIrq: false,
      previousDoIrq: false,
      nmi: reader.get(boolean),
      previousNmi: false,
      doNmi: false,
      ram: Uint8List.fromList(reader.get(list(uint8))),
      oamDma: reader.get(boolean),
      oamDmaStarted: reader.get(boolean),
      oamDmaOffset: reader.get(uint8),
      oamDmaValue: reader.get(uint8),
      dmcDma: reader.get(boolean),
      dmcDmaPhase: _skipLegacyDmcFields(reader),
      dmcDmaHaltAt: 0,
      oamDmaPage: reader.get(uint8),
      cycles: reader.get(nesdUint64),
      consoleCycles: 0,
      callStack: [],
    );
  }

  factory _version1(PayloadReader reader) {
    return CPUState(
      PC: reader.get(uint16),
      SP: reader.get(uint8),
      A: reader.get(uint8),
      X: reader.get(uint8),
      Y: reader.get(uint8),
      P: reader.get(uint8),
      irq: reader.get(uint8),
      doIrq: reader.get(boolean),
      previousDoIrq: reader.get(boolean),
      nmi: reader.get(boolean),
      previousNmi: reader.get(boolean),
      doNmi: reader.get(boolean),
      ram: Uint8List.fromList(reader.get(list(uint8))),
      oamDma: reader.get(boolean),
      oamDmaStarted: reader.get(boolean),
      oamDmaOffset: reader.get(uint8),
      oamDmaValue: reader.get(uint8),
      dmcDma: reader.get(boolean),
      dmcDmaPhase: _skipLegacyDmcFields(reader),
      dmcDmaHaltAt: 0,
      oamDmaPage: reader.get(uint8),
      cycles: reader.get(nesdUint64),
      consoleCycles: 0,
      callStack: reader.get(list(uint16)),
    );
  }

  factory _version2(PayloadReader reader) {
    return CPUState(
      PC: reader.get(uint16),
      SP: reader.get(uint8),
      A: reader.get(uint8),
      X: reader.get(uint8),
      Y: reader.get(uint8),
      P: reader.get(uint8),
      irq: reader.get(uint8),
      doIrq: reader.get(boolean),
      previousDoIrq: reader.get(boolean),
      nmi: reader.get(boolean),
      previousNmi: reader.get(boolean),
      doNmi: reader.get(boolean),
      ram: Uint8List.fromList(reader.get(list(uint8))),
      oamDma: reader.get(boolean),
      oamDmaStarted: reader.get(boolean),
      oamDmaOffset: reader.get(uint8),
      oamDmaValue: reader.get(uint8),
      dmcDma: reader.get(boolean),
      dmcDmaPhase: _skipLegacyDmcFields(reader),
      dmcDmaHaltAt: 0,
      oamDmaPage: reader.get(uint8),
      cycles: reader.get(nesdUint64),
      consoleCycles: reader.get(nesdUint64),
      callStack: reader.get(list(uint16)),
    );
  }

  factory _version3(PayloadReader reader) {
    return CPUState(
      PC: reader.get(uint16),
      SP: reader.get(uint8),
      A: reader.get(uint8),
      X: reader.get(uint8),
      Y: reader.get(uint8),
      P: reader.get(uint8),
      irq: reader.get(uint8),
      doIrq: reader.get(boolean),
      previousDoIrq: reader.get(boolean),
      nmi: reader.get(boolean),
      previousNmi: reader.get(boolean),
      doNmi: reader.get(boolean),
      ram: reader.get(uint8List(lengthType: uint32)),
      oamDma: reader.get(boolean),
      oamDmaStarted: reader.get(boolean),
      oamDmaOffset: reader.get(uint8),
      oamDmaValue: reader.get(uint8),
      dmcDma: reader.get(boolean),
      dmcDmaPhase: _skipLegacyDmcFields(reader),
      dmcDmaHaltAt: 0,
      oamDmaPage: reader.get(uint8),
      cycles: reader.get(nesdUint64),
      consoleCycles: reader.get(nesdUint64),
      callStack: reader.get(uint16List(lengthType: uint32)),
    );
  }

  factory _version4(PayloadReader reader) {
    return CPUState(
      PC: reader.get(uint16),
      SP: reader.get(uint8),
      A: reader.get(uint8),
      X: reader.get(uint8),
      Y: reader.get(uint8),
      P: reader.get(uint8),
      irq: reader.get(uint8),
      doIrq: reader.get(boolean),
      previousDoIrq: reader.get(boolean),
      nmi: reader.get(boolean),
      previousNmi: reader.get(boolean),
      doNmi: reader.get(boolean),
      ram: reader.get(uint8List(lengthType: uint32)),
      oamDma: reader.get(boolean),
      oamDmaStarted: reader.get(boolean),
      oamDmaOffset: reader.get(uint8),
      oamDmaValue: reader.get(uint8),
      dmcDma: reader.get(boolean),
      dmcDmaPhase: _skipLegacyDmcFields(reader),
      dmcDmaHaltAt: 0,
      oamDmaPage: reader.get(uint8),
      cycles: reader.get(nesdUint64),
      consoleCycles: reader.get(nesdUint64),
      callStack: reader.get(uint16List(lengthType: uint32)),
      openBus: reader.get(uint8),
    );
  }

  factory _version5(PayloadReader reader) {
    return CPUState(
      PC: reader.get(uint16),
      SP: reader.get(uint8),
      A: reader.get(uint8),
      X: reader.get(uint8),
      Y: reader.get(uint8),
      P: reader.get(uint8),
      irq: reader.get(uint8),
      doIrq: reader.get(boolean),
      previousDoIrq: reader.get(boolean),
      nmi: reader.get(boolean),
      previousNmi: reader.get(boolean),
      doNmi: reader.get(boolean),
      ram: reader.get(uint8List(lengthType: uint32)),
      oamDma: reader.get(boolean),
      oamDmaStarted: reader.get(boolean),
      oamDmaOffset: reader.get(uint8),
      oamDmaValue: reader.get(uint8),
      dmcDma: reader.get(boolean),
      dmcDmaPhase: reader.get(uint8),
      dmcDmaHaltAt: reader.get(nesdUint64),
      oamDmaPage: reader.get(uint8),
      cycles: reader.get(nesdUint64),
      consoleCycles: reader.get(nesdUint64),
      callStack: reader.get(uint16List(lengthType: uint32)),
      openBus: reader.get(uint8),
    );
  }

  static int _skipLegacyDmcFields(PayloadReader reader) {
    reader
      ..get(boolean)
      ..get(boolean)
      ..get(uint8);

    return 0;
  }

  void serialize(PayloadWriter writer) {
    writer
      ..set(uint8, 5) // version
      ..set(uint16, PC)
      ..set(uint8, SP)
      ..set(uint8, A)
      ..set(uint8, X)
      ..set(uint8, Y)
      ..set(uint8, P)
      ..set(uint8, irq)
      ..set(boolean, doIrq)
      ..set(boolean, previousDoIrq)
      ..set(boolean, nmi)
      ..set(boolean, previousNmi)
      ..set(boolean, doNmi)
      ..set(uint8List(lengthType: uint32), ram)
      ..set(boolean, oamDma)
      ..set(boolean, oamDmaStarted)
      ..set(uint8, oamDmaOffset)
      ..set(uint8, oamDmaValue)
      ..set(boolean, dmcDma)
      ..set(uint8, dmcDmaPhase)
      ..set(nesdUint64, dmcDmaHaltAt)
      ..set(uint8, oamDmaPage)
      ..set(nesdUint64, cycles)
      ..set(nesdUint64, consoleCycles)
      ..set(uint16List(lengthType: uint32), Uint16List.fromList(callStack))
      ..set(uint8, openBus);
  }
}
