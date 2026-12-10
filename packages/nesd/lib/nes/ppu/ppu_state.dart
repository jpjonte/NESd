// the register names don't match dart naming conventions
// ignore_for_file: non_constant_identifier_names

import 'dart:typed_data';

import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/ppu/frame_buffer.dart';
import 'package:nesd/nes/ppu/sprite_output.dart';
import 'package:nesd/nes/serialization/nesd_uint64.dart';

class PPUState({
  required final int PPUCTRL,
  required final int PPUMASK,
  required final int PPUSTATUS,
  required final int OAMADDR,
  required final int OAMDATA,
  required final int PPUSCROLL,
  required final int PPUDATA,
  required final int v,
  required final int t,
  required final int x,
  required final int w,
  required final Uint8List ram,
  required final Uint8List oam,
  required final Uint8List secondaryOam,
  required final Uint8List palette,
  required final FrameBuffer? frameBuffer,
  required final int consoleCycles,
  required final int cycles,
  required final int cycle,
  required final int scanline,
  required final int frames,
  required final int nametableLatch,
  required final int patternTableHighLatch,
  required final int patternTableLowLatch,
  required final int attributeTableLatch,
  required final int attribute,
  required final int oamBuffer,
  required final int spriteCount,
  required final int secondarySpriteCount,
  required final bool sprite0OnNextLine,
  required final bool sprite0OnCurrentLine,
  required final List<SpriteOutputState> spriteOutputs,
  final int patternTableHighShift = 0,
  final int patternTableLowShift = 0,
  final int attributeTableHighShift = 0,
  final int attributeTableLowShift = 0,

  /// Open-bus value behind the PPU registers.
  final int decay = 0,
  List<int>? decayRefreshedAt,
  final Uint8List? bgWindow,
  final int patternTableLow2Latch = 0,
  final int patternTableHigh2Latch = 0,
  final int spriteEvalPhase = 0,
  final int oam2Address = 0,
  final bool oam2Frozen = false,
  final int oamCorruptionSeed = 0,
}) {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => PPUState.version0(reader),
      1 => PPUState.version1(reader),
      2 => PPUState.version2(reader),
      3 => PPUState.version3(reader),
      4 => PPUState.version4(reader),
      5 => PPUState.version5(reader),
      6 => PPUState.version6(reader),
      7 => PPUState._version7(reader, hasOamCorruptionSeed: false),
      8 => PPUState._version7(reader, hasOamCorruptionSeed: true),
      _ => throw InvalidSerializationVersion('PPUState', version),
    };
  }

  factory version0(PayloadReader reader) {
    return PPUState(
      PPUCTRL: reader.get(uint8),
      PPUMASK: reader.get(uint8),
      PPUSTATUS: reader.get(uint8),
      OAMADDR: reader.get(uint8),
      OAMDATA: reader.get(uint8),
      PPUSCROLL: reader.get(uint8),
      PPUDATA: reader.get(uint8),
      v: reader.get(uint16),
      t: reader.get(uint16),
      x: reader.get(uint8),
      w: reader.get(uint8),
      ram: reader.get(uint8List(lengthType: uint32)),
      oam: reader.get(uint8List(lengthType: uint32)),
      secondaryOam: reader.get(uint8List(lengthType: uint32)),
      palette: reader.get(uint8List(lengthType: uint32)),
      frameBuffer: FrameBuffer.deserialize(reader),
      consoleCycles: 0,
      cycles: reader.get(nesdUint64),
      cycle: reader.get(uint8),
      scanline: reader.get(uint8),
      frames: reader.get(uint8),
      nametableLatch: reader.get(uint8),
      patternTableHighLatch: reader.get(uint8),
      patternTableLowLatch: reader.get(uint8),
      patternTableHighShift: reader.get(uint8),
      patternTableLowShift: reader.get(uint8),
      attributeTableLatch: reader.get(uint8),
      attributeTableHighShift: reader.get(uint8),
      attributeTableLowShift: reader.get(uint8),
      attribute: reader.get(uint8),
      oamBuffer: _oamBufferAfterLegacyPointer(reader, uint8),
      spriteCount: reader.get(uint8),
      secondarySpriteCount: reader.get(uint8),
      sprite0OnNextLine: reader.get(boolean),
      sprite0OnCurrentLine: reader.get(boolean),
      spriteOutputs: SpriteOutputState.deserializeList(reader),
    );
  }

  factory version1(PayloadReader reader) {
    return PPUState(
      PPUCTRL: reader.get(uint8),
      PPUMASK: reader.get(uint8),
      PPUSTATUS: reader.get(uint8),
      OAMADDR: reader.get(uint8),
      OAMDATA: reader.get(uint8),
      PPUSCROLL: reader.get(uint8),
      PPUDATA: reader.get(uint8),
      v: reader.get(uint16),
      t: reader.get(uint16),
      x: reader.get(uint8),
      w: reader.get(uint8),
      ram: reader.get(uint8List(lengthType: uint32)),
      oam: reader.get(uint8List(lengthType: uint32)),
      secondaryOam: reader.get(uint8List(lengthType: uint32)),
      palette: reader.get(uint8List(lengthType: uint32)),
      frameBuffer: FrameBuffer.deserialize(reader),
      consoleCycles: reader.get(nesdUint64),
      cycles: reader.get(nesdUint64),
      cycle: reader.get(uint8),
      scanline: reader.get(uint8),
      frames: reader.get(uint8),
      nametableLatch: reader.get(uint8),
      patternTableHighLatch: reader.get(uint8),
      patternTableLowLatch: reader.get(uint8),
      patternTableHighShift: reader.get(uint8),
      patternTableLowShift: reader.get(uint8),
      attributeTableLatch: reader.get(uint8),
      attributeTableHighShift: reader.get(uint8),
      attributeTableLowShift: reader.get(uint8),
      attribute: reader.get(uint8),
      oamBuffer: _oamBufferAfterLegacyPointer(reader, uint8),
      spriteCount: reader.get(uint8),
      secondarySpriteCount: reader.get(uint8),
      sprite0OnNextLine: reader.get(boolean),
      sprite0OnCurrentLine: reader.get(boolean),
      spriteOutputs: SpriteOutputState.deserializeList(reader),
    );
  }

  factory version2(PayloadReader reader) {
    return PPUState(
      PPUCTRL: reader.get(uint8),
      PPUMASK: reader.get(uint8),
      PPUSTATUS: reader.get(uint8),
      OAMADDR: reader.get(uint8),
      OAMDATA: reader.get(uint8),
      PPUSCROLL: reader.get(uint8),
      PPUDATA: reader.get(uint8),
      v: reader.get(uint16),
      t: reader.get(uint16),
      x: reader.get(uint8),
      w: reader.get(uint8),
      ram: reader.get(uint8List(lengthType: uint32)),
      oam: reader.get(uint8List(lengthType: uint32)),
      secondaryOam: reader.get(uint8List(lengthType: uint32)),
      palette: reader.get(uint8List(lengthType: uint32)),
      frameBuffer: FrameBuffer.deserialize(reader),
      consoleCycles: reader.get(nesdUint64),
      cycles: reader.get(nesdUint64),
      cycle: reader.get(uint16),
      scanline: reader.get(uint16),
      frames: reader.get(uint32),
      nametableLatch: reader.get(uint8),
      patternTableHighLatch: reader.get(uint8),
      patternTableLowLatch: reader.get(uint8),
      patternTableHighShift: reader.get(uint16),
      patternTableLowShift: reader.get(uint16),
      attributeTableLatch: reader.get(uint8),
      attributeTableHighShift: reader.get(uint8),
      attributeTableLowShift: reader.get(uint8),
      attribute: reader.get(uint8),
      oamBuffer: _oamBufferAfterLegacyPointer(reader, uint16),
      spriteCount: reader.get(uint8),
      secondarySpriteCount: reader.get(uint8),
      sprite0OnNextLine: reader.get(boolean),
      sprite0OnCurrentLine: reader.get(boolean),
      spriteOutputs: SpriteOutputState.deserializeList(reader),
    );
  }

  factory version3(PayloadReader reader) =>
      PPUState._widened(reader, readFrame: FrameBuffer.deserialize);

  factory version4(PayloadReader reader) => PPUState._widened(
    reader,
    readFrame: (reader) =>
        reader.get(uint8) == 1 ? FrameBuffer.deserialize(reader) : null,
  );

  factory _widened(
    PayloadReader reader, {
    required FrameBuffer? Function(PayloadReader reader) readFrame,
  }) {
    return PPUState(
      PPUCTRL: reader.get(uint8),
      PPUMASK: reader.get(uint8),
      PPUSTATUS: reader.get(uint8),
      OAMADDR: reader.get(uint8),
      OAMDATA: reader.get(uint8),
      PPUSCROLL: reader.get(uint8),
      PPUDATA: reader.get(uint8),
      v: reader.get(uint16),
      t: reader.get(uint16),
      x: reader.get(uint8),
      w: reader.get(uint8),
      ram: reader.get(uint8List(lengthType: uint32)),
      oam: reader.get(uint8List(lengthType: uint32)),
      secondaryOam: reader.get(uint8List(lengthType: uint32)),
      palette: reader.get(uint8List(lengthType: uint32)),
      frameBuffer: readFrame(reader),
      consoleCycles: reader.get(nesdUint64),
      cycles: reader.get(nesdUint64),
      cycle: reader.get(uint16),
      scanline: reader.get(uint16),
      frames: reader.get(uint32),
      nametableLatch: reader.get(uint8),
      patternTableHighLatch: reader.get(uint8),
      patternTableLowLatch: reader.get(uint8),
      patternTableHighShift: reader.get(uint16),
      patternTableLowShift: reader.get(uint16),
      attributeTableLatch: reader.get(uint8),
      attributeTableHighShift: reader.get(uint8),
      attributeTableLowShift: reader.get(uint8),
      attribute: reader.get(uint8),
      oamBuffer: _oamBufferAfterLegacyPointer(reader, uint16),
      spriteCount: reader.get(uint8),
      secondarySpriteCount: reader.get(uint8),
      sprite0OnNextLine: reader.get(boolean),
      sprite0OnCurrentLine: reader.get(boolean),
      spriteOutputs: SpriteOutputState.deserializeList(reader),
      decay: reader.get(uint8),
      decayRefreshedAt: reader.get(uint32List()),
    );
  }

  factory version5(PayloadReader reader) {
    return PPUState(
      PPUCTRL: reader.get(uint8),
      PPUMASK: reader.get(uint8),
      PPUSTATUS: reader.get(uint8),
      OAMADDR: reader.get(uint8),
      OAMDATA: reader.get(uint8),
      PPUSCROLL: reader.get(uint8),
      PPUDATA: reader.get(uint8),
      v: reader.get(uint16),
      t: reader.get(uint16),
      x: reader.get(uint8),
      w: reader.get(uint8),
      ram: reader.get(uint8List(lengthType: uint32)),
      oam: reader.get(uint8List(lengthType: uint32)),
      secondaryOam: reader.get(uint8List(lengthType: uint32)),
      palette: reader.get(uint8List(lengthType: uint32)),
      frameBuffer: reader.get(uint8) == 1
          ? FrameBuffer.deserialize(reader)
          : null,
      consoleCycles: reader.get(nesdUint64),
      cycles: reader.get(nesdUint64),
      cycle: reader.get(uint16),
      scanline: reader.get(uint16),
      frames: reader.get(uint32),
      nametableLatch: reader.get(uint8),
      patternTableHighLatch: reader.get(uint8),
      patternTableLowLatch: reader.get(uint8),
      patternTableHigh2Latch: reader.get(uint8),
      patternTableLow2Latch: reader.get(uint8),
      bgWindow: reader.get(uint8List(lengthType: uint32)),
      attributeTableLatch: reader.get(uint8),
      attribute: reader.get(uint8),
      oamBuffer: _oamBufferAfterLegacyPointer(reader, uint16),
      spriteCount: reader.get(uint8),
      secondarySpriteCount: reader.get(uint8),
      sprite0OnNextLine: reader.get(boolean),
      sprite0OnCurrentLine: reader.get(boolean),
      spriteOutputs: SpriteOutputState.deserializeList(reader),
      decay: reader.get(uint8),
      decayRefreshedAt: reader.get(uint32List()),
    );
  }

  factory version6(PayloadReader reader) {
    return PPUState(
      PPUCTRL: reader.get(uint8),
      PPUMASK: reader.get(uint8),
      PPUSTATUS: reader.get(uint8),
      OAMADDR: reader.get(uint8),
      OAMDATA: reader.get(uint8),
      PPUSCROLL: reader.get(uint8),
      PPUDATA: reader.get(uint8),
      v: reader.get(uint16),
      t: reader.get(uint16),
      x: reader.get(uint8),
      w: reader.get(uint8),
      ram: reader.get(uint8List(lengthType: uint32)),
      oam: reader.get(uint8List(lengthType: uint32)),
      secondaryOam: reader.get(uint8List(lengthType: uint32)),
      palette: reader.get(uint8List(lengthType: uint32)),
      frameBuffer: reader.get(uint8) == 1
          ? FrameBuffer.deserialize(reader)
          : null,
      consoleCycles: reader.get(nesdUint64),
      cycles: reader.get(nesdUint64),
      cycle: reader.get(uint16),
      scanline: reader.get(uint16),
      frames: reader.get(uint32),
      nametableLatch: reader.get(uint8),
      patternTableHighLatch: reader.get(uint8),
      patternTableLowLatch: reader.get(uint8),
      patternTableHigh2Latch: reader.get(uint8),
      patternTableLow2Latch: reader.get(uint8),
      bgWindow: reader.get(uint8List(lengthType: uint32)),
      attributeTableLatch: reader.get(uint8),
      attribute: reader.get(uint8),
      oamBuffer: _oamBufferAfterLegacyPointer(reader, uint16),
      spriteEvalPhase: reader.get(uint8),
      spriteCount: reader.get(uint8),
      secondarySpriteCount: reader.get(uint8),
      sprite0OnNextLine: reader.get(boolean),
      sprite0OnCurrentLine: reader.get(boolean),
      spriteOutputs: SpriteOutputState.deserializeList(reader),
      decay: reader.get(uint8),
      decayRefreshedAt: reader.get(uint32List()),
    );
  }

  factory _version7(
    PayloadReader reader, {
    required bool hasOamCorruptionSeed,
  }) {
    return PPUState(
      PPUCTRL: reader.get(uint8),
      PPUMASK: reader.get(uint8),
      PPUSTATUS: reader.get(uint8),
      OAMADDR: reader.get(uint8),
      OAMDATA: reader.get(uint8),
      PPUSCROLL: reader.get(uint8),
      PPUDATA: reader.get(uint8),
      v: reader.get(uint16),
      t: reader.get(uint16),
      x: reader.get(uint8),
      w: reader.get(uint8),
      ram: reader.get(uint8List(lengthType: uint32)),
      oam: reader.get(uint8List(lengthType: uint32)),
      secondaryOam: reader.get(uint8List(lengthType: uint32)),
      palette: reader.get(uint8List(lengthType: uint32)),
      frameBuffer: reader.get(uint8) == 1
          ? FrameBuffer.deserialize(reader)
          : null,
      consoleCycles: reader.get(nesdUint64),
      cycles: reader.get(nesdUint64),
      cycle: reader.get(uint16),
      scanline: reader.get(uint16),
      frames: reader.get(uint32),
      nametableLatch: reader.get(uint8),
      patternTableHighLatch: reader.get(uint8),
      patternTableLowLatch: reader.get(uint8),
      patternTableHigh2Latch: reader.get(uint8),
      patternTableLow2Latch: reader.get(uint8),
      bgWindow: reader.get(uint8List(lengthType: uint32)),
      attributeTableLatch: reader.get(uint8),
      attribute: reader.get(uint8),
      oamBuffer: reader.get(uint8),
      spriteEvalPhase: reader.get(uint8),
      spriteCount: reader.get(uint8),
      secondarySpriteCount: reader.get(uint8),
      sprite0OnNextLine: reader.get(boolean),
      sprite0OnCurrentLine: reader.get(boolean),
      oam2Address: reader.get(uint8),
      oam2Frozen: reader.get(boolean),
      spriteOutputs: SpriteOutputState.deserializeList(reader),
      decay: reader.get(uint8),
      decayRefreshedAt: reader.get(uint32List()),
      oamCorruptionSeed: hasOamCorruptionSeed ? reader.get(uint8) : 0,
    );
  }

  static int _oamBufferAfterLegacyPointer(
    PayloadReader reader,
    PayloadType<int> pointerType,
  ) {
    reader.get(pointerType);

    return reader.get(uint8);
  }

  /// Frame each decay bit was last refreshed in.
  final List<int> decayRefreshedAt =
      decayRefreshedAt ?? const [0, 0, 0, 0, 0, 0, 0, 0];

  void serialize(PayloadWriter writer, {bool includeFrame = true}) {
    final frame = includeFrame ? frameBuffer : null;

    writer
      ..set(uint8, 8) // version
      ..set(uint8, PPUCTRL)
      ..set(uint8, PPUMASK)
      ..set(uint8, PPUSTATUS)
      ..set(uint8, OAMADDR)
      ..set(uint8, OAMDATA)
      ..set(uint8, PPUSCROLL)
      ..set(uint8, PPUDATA)
      ..set(uint16, v)
      ..set(uint16, t)
      ..set(uint8, x)
      ..set(uint8, w)
      ..set(uint8List(lengthType: uint32), ram)
      ..set(uint8List(lengthType: uint32), oam)
      ..set(uint8List(lengthType: uint32), secondaryOam)
      ..set(uint8List(lengthType: uint32), palette)
      ..set(uint8, frame == null ? 0 : 1);

    frame?.serialize(writer);

    writer
      ..set(nesdUint64, consoleCycles)
      ..set(nesdUint64, cycles)
      ..set(uint16, cycle)
      ..set(uint16, scanline)
      ..set(uint32, frames)
      ..set(uint8, nametableLatch)
      ..set(uint8, patternTableHighLatch)
      ..set(uint8, patternTableLowLatch)
      ..set(uint8, patternTableHigh2Latch)
      ..set(uint8, patternTableLow2Latch)
      ..set(uint8List(lengthType: uint32), bgWindow ?? Uint8List(16))
      ..set(uint8, attributeTableLatch)
      ..set(uint8, attribute)
      ..set(uint8, oamBuffer)
      ..set(uint8, spriteEvalPhase)
      ..set(uint8, spriteCount)
      ..set(uint8, secondarySpriteCount)
      ..set(boolean, sprite0OnNextLine)
      ..set(boolean, sprite0OnCurrentLine)
      ..set(uint8, oam2Address)
      ..set(boolean, oam2Frozen);

    SpriteOutputState.serializeList(writer, spriteOutputs);

    writer
      ..set(uint8, decay)
      ..set(uint32List(), Uint32List.fromList(decayRefreshedAt))
      ..set(uint8, oamCorruptionSeed);
  }
}
