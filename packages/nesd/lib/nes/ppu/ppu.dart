// register names don't follow dart naming conventions
// ignore_for_file: non_constant_identifier_names

import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:nesd/extension/bit_extension.dart';
import 'package:nesd/nes/bus.dart';
import 'package:nesd/nes/cartridge/mapper/mapper.dart' show MemoryMapping;
import 'package:nesd/nes/ppu/four_bpp_address.dart';
import 'package:nesd/nes/ppu/frame_buffer.dart';
import 'package:nesd/nes/ppu/palette/nes_palette.dart';
import 'package:nesd/nes/ppu/palette/vt_palette.dart';
import 'package:nesd/nes/ppu/ppu_state.dart';
import 'package:nesd/nes/ppu/sprite_output.dart';
import 'package:nesd/nes/region.dart';

const ntscConsoleCyclesPerCycle = 4;
const palConsoleCyclesPerCycle = 5;

const ntscPreRenderScanline = 261;
const palPreRenderScanline = 311;

const vblankScanline = 241;

const _ppuBlockAddressWidth = 10;
const _ppuBlockSize = 1 << _ppuBlockAddressWidth;
const _ppuBlockMask = _ppuBlockSize - 1;
const _ppuBlockCount = 0x4000 ~/ _ppuBlockSize;

const _visiblePhase = 0;
const _preRenderPhase = 1;
const _vblankPhase = 2;
const _idlePhase = 3;

// A declaring `bus` would be laid out ahead of the hot fields below.
// ignore: use_declaring_parameters
class PPU(this.bus) {
  // In the Dart VM, only an object's first 256 bytes are unboxed, so declare
  // frequently used variables first
  int cycle = 0;
  int scanline = 0;
  int cycles = 0;
  int consoleCycles = 0;
  int _consoleCyclesPerCycle = ntscConsoleCyclesPerCycle;
  int _preRenderScanline = ntscPreRenderScanline;
  int frames = 0;

  int _scanlinePhase = _visiblePhase;

  int _pixelBase = 0;
  int _pendingDelays = 0;
  int oamCorruptionSeed = 0;

  // during rendering: scroll position, outside rendering: VRAM address
  int v = 0;
  // during rendering: starting coarse X scroll, starting Y scroll
  // outside rendering: scroll or VRAM address
  int t = 0;
  // fine X scroll
  int x = 0;

  int _bgWindowPos = 0;

  int _bgPatternBase = 0;

  int nametableLatch = 0;
  int attributeTableLatch = 0;
  int attribute = 0;
  int patternTableLowLatch = 0;
  int patternTableHighLatch = 0;

  int OAMADDR = 0x00;
  int oamBuffer = 0;

  int _oam2Address = 0;

  int spriteEvalPhase = _spriteEvalDone;
  int _spriteRangeMinY = 0;
  int secondarySpriteCount = 0;
  int _fetchedSpriteY = 0xff;
  int _fetchedSpriteTile = 0xff;

  int PPUCTRL = 0x00;
  int PPUSTATUS = 0x00;

  final Bus bus;

  int spriteCount = 0;

  int PPUMASK = 0x00;
  int OAMDATA = 0x00;
  int PPUSCROLL = 0x00;
  int PPUDATA = 0x00;

  // first or second write toggle
  int w = 0;

  int get v_coarseScroll => v & 0x3ff; // tile X and Y
  int get v_coarseX => v & 0x1F; // tile X
  int get v_coarseY => (v >> 5) & 0x1F; // tile Y
  int get v_nametable => (v >> 10) & 0x3;
  int get v_nametableX => (v >> 10) & 0x1;
  int get v_nametableY => (v >> 11) & 0x1;
  int get v_fineY => (v >> 12) & 0x7;

  set v_coarseX(int value) => v = (v & 0xFFE0) | (value & 0x1F);
  set v_coarseY(int value) => v = (v & 0xFC1F) | ((value & 0x1F) << 5);
  set v_nametableX(int value) => v = v.setBit(10, value);
  set v_nametableY(int value) => v = v.setBit(11, value);
  set v_fineY(int value) => v = (v & 0x0FFF) | ((value & 0x7) << 12);

  int get t_coarseX => t & 0x1F;
  int get t_coarseY => (t >> 5) & 0x1F;
  int get t_nametableX => (t >> 10) & 0x1;
  int get t_nametableY => (t >> 11) & 0x1;
  int get t_fineY => (t >> 12) & 0x7;

  int get PPUCTRL_N => PPUCTRL & 0x3; // nametable address
  int get PPUCTRL_I => (PPUCTRL >> 2) & 1; // VRAM address increment
  int get PPUCTRL_S => (PPUCTRL >> 3) & 1; // sprite pattern table address (8x8)
  int get PPUCTRL_B => (PPUCTRL >> 4) & 1; // background pattern table address
  int get PPUCTRL_H => (PPUCTRL >> 5) & 1; // sprite size
  int get PPUCTRL_X => PPUCTRL & 1; // scroll X high bit
  int get PPUCTRL_Y => (PPUCTRL >> 1) & 1; // scroll Y high bit

  int get PPUMASK_Gr => PPUMASK & 1; // greyscale
  int get PPUMASK_ER => (PPUMASK >> 5) & 1; // emphasize red
  int get PPUMASK_EG => (PPUMASK >> 6) & 1; // emphasize green
  int get PPUMASK_EB => (PPUMASK >> 7) & 1; // emphasize blue

  int get PPUSTATUS_O => (PPUSTATUS >> 5) & 1; // sprite overflow
  int get PPUSTATUS_S => (PPUSTATUS >> 6) & 1; // sprite 0 hit
  int get PPUSTATUS_V => (PPUSTATUS >> 7) & 1; // vblank active

  set PPUSTATUS_O(int value) => PPUSTATUS = PPUSTATUS.setBit(5, value);
  set PPUSTATUS_S(int value) => PPUSTATUS = PPUSTATUS.setBit(6, value);
  set PPUSTATUS_V(int value) => PPUSTATUS = PPUSTATUS.setBit(7, value);

  final Uint8List ram = Uint8List(0x0800);
  final Uint8List oam = Uint8List(0x0100);
  final Uint8List secondaryOam = Uint8List(0x20);
  final Uint8List palette = Uint8List(0x100);
  // Precomputed final RGB colors per palette entry
  // (greyscale + emphasis already applied)
  final Uint32List _paletteLut = Uint32List(0x80);

  final Uint16List _paletteIndexLut = Uint16List(0x80);

  Uint32List _systemPalette = defaultPalette;

  Region _region = Region.ntsc;

  int _emphasisBase = 0;

  @visibleForTesting
  Uint32List get paletteLut => _paletteLut;

  @visibleForTesting
  Uint16List get paletteIndexLut => _paletteIndexLut;

  Uint32List get systemPalette => _systemPalette;

  set systemPalette(Uint32List value) {
    if (value.length != nesPaletteLength) {
      throw ArgumentError.value(
        value.length,
        'value',
        'expected $nesPaletteLength entries',
      );
    }

    _systemPalette = value;

    _rebuildPaletteLut();
  }

  final FrameBuffer frameBuffer = FrameBuffer(width: 256, height: 240);
  Uint16List get frameIndices => _presentedIndices;

  Uint16List _presentedIndices = Uint16List(256 * 240);
  Uint16List _drawingIndices = Uint16List(256 * 240);

  bool _frameIndicesValid = false;
  bool _framePixelsInjected = false;
  bool _frameUsedExtendedColors = false;

  bool get frameIndicesValid => _frameIndicesValid;
  final List<MemoryMapping?> _ppuBlocks = List<MemoryMapping?>.filled(
    _ppuBlockCount,
    null,
  );

  /// Block table for the VT03+ 16 KiB 4bpp pattern space.
  final List<MemoryMapping?> _fourBppBlocks = List<MemoryMapping?>.filled(
    _ppuBlockCount,
    null,
  );

  /// EVA pattern space, 2bpp view: 8 EVA x 8 blocks.
  final List<MemoryMapping?> _evaBlocks2bpp = List<MemoryMapping?>.filled(
    64,
    null,
  );

  /// EVA pattern space, 4bpp view: 8 EVA x 16 blocks.
  final List<MemoryMapping?> _evaBlocks4bpp = List<MemoryMapping?>.filled(
    128,
    null,
  );

  bool _showBackground = false;
  bool _showSprites = false;

  static const _maskLatency = 3;

  int decay = 0;

  final List<int> decayRefreshedAt = List<int>.filled(8, 0);

  static const _decayFrames = 36;

  bool _renderingAtSkipDecision = false;
  bool _showLeftBackground = false;
  bool _showLeftSprites = false;
  bool _nmiEnabled = false;

  bool _suppressVblank = false;

  int _maskDelay = 0;

  int _spriteNametableAddress = 0;
  int _spritePatternLowAddress = 0;
  int _spritePatternLowData = 0;
  int _spritePatternHighAddress = 0;
  int _spritePatternHighData = 0;

  static const _dataReadLatency = 6;

  int _dataReadDelay = 0;
  int _dataReadAddress = 0;

  static const _vUpdateLatency = 4;

  int _vUpdateDelay = 0;
  int _pendingV = 0;

  /// Set by NES at power-on; skips the empty mapper hook for mappers
  /// that don't watch the PPU address bus.
  bool mapperNeedsPpuAddress = false;

  bool mapperNeedsOnlyA12Edges = false;

  int _mapperA12 = -1;

  bool mapperNeedsPpuReads = false;

  bool mapperNeedsExtendedPpuRegisters = false;

  bool extendedPalette = false;

  bool _extendedColors = false;

  bool get extendedColors => _extendedColors;

  set extendedColors(bool value) {
    if (value == _extendedColors) {
      return;
    }

    _extendedColors = value;

    _frameUsedExtendedColors |= value;

    _rebuildPaletteLut();
  }

  bool bgFourBpp = false;
  bool spriteFourBpp = false;
  bool wideVideoBus = false;

  bool bgExtension = false;
  bool spriteExtension = false;
  bool spriteSixteenPixels = false;

  int bgEvaBit2 = 0;
  int vrwb = 0;

  int get preRenderScanline => _preRenderScanline;

  int patternTableHigh2Latch = 0;
  int patternTableLow2Latch = 0;

  /// Decoded background pixels for the two tiles currently held by the
  /// shift registers.
  final Uint8List _bgWindow = Uint8List(16);

  late final Uint32List _bgWindowWords = _bgWindow.buffer.asUint32List();

  final Uint32List _patternSpreadLeft = _patternSpread(4);
  final Uint32List _patternSpreadRight = _patternSpread(0);

  bool _oam2Frozen = false;

  bool get oamCorruption => _oamCorruption;

  set oamCorruption(bool value) {
    _oamCorruption = value;

    if (!value) {
      oamCorruptionSeed = 0;
    }
  }

  bool _oamCorruption = true;

  static const _spriteEvalY = 1;
  static const _spriteEvalCopy1 = 2;
  static const _spriteEvalCopy3 = 4;
  static const _spriteEvalScan0 = 5;
  static const _spriteEvalOverflowEnd = 8;
  static const _spriteEvalDone = 9;

  bool sprite0OnNextLine = false;
  bool sprite0OnCurrentLine = false;

  final _spriteOutputs = List.generate(64, (_) => SpriteOutput());

  int _spriteSyncX = 0;

  bool _spriteSyncRendering = false;

  bool _spriteSkippedDot = false;

  /// bits 0-1 = planes 0/1
  /// bits 2-3 = OAM palette
  /// bit 4 = priority
  /// bits 5-6 = planes 2/3 (4bpp only)
  /// bit 7 = opaque pixel of sprite 0
  final Uint8List _spriteLine = Uint8List(256);

  final Uint8List _blankSpriteLine = Uint8List(256);

  bool removeSpriteLimit = false;

  int _spriteSlotCount = _hardwareSpriteSlots;

  int _extraSpriteStart = 0x100;

  static const _hardwareSpriteSlots = 8;

  void _resetSpriteLatches() {
    _oam2Address = 0;
    _oam2Frozen = false;
    _fetchedSpriteY = 0xff;
    _fetchedSpriteTile = 0xff;
    _spriteSlotCount = _hardwareSpriteSlots;
    _extraSpriteStart = 0x100;
    _maskDelay = 0;
    oamCorruptionSeed = 0;
    _dataReadDelay = 0;
    _vUpdateDelay = 0;
    _pendingDelays = 0;
  }

  PPUState get state {
    _advanceSprites(_spriteX);

    return _currentState();
  }

  PPUState _currentState() => PPUState(
    PPUCTRL: PPUCTRL,
    PPUMASK: PPUMASK,
    PPUSTATUS: PPUSTATUS,
    OAMADDR: OAMADDR,
    OAMDATA: OAMDATA,
    PPUSCROLL: PPUSCROLL,
    PPUDATA: PPUDATA,
    v: _vUpdateDelay != 0 ? _pendingV : v,
    t: t,
    x: x,
    w: w,
    ram: ram,
    oam: oam,
    secondaryOam: secondaryOam,
    palette: palette,
    frameBuffer: frameBuffer,
    consoleCycles: consoleCycles,
    cycles: cycles,
    cycle: cycle,
    scanline: scanline,
    frames: frames,
    nametableLatch: nametableLatch,
    patternTableHighLatch: patternTableHighLatch,
    patternTableLowLatch: patternTableLowLatch,
    bgWindow: _normalizedWindow(),
    patternTableLow2Latch: patternTableLow2Latch,
    patternTableHigh2Latch: patternTableHigh2Latch,
    attributeTableLatch: attributeTableLatch,
    attribute: attribute,
    oamBuffer: oamBuffer,
    spriteEvalPhase: spriteEvalPhase,
    spriteCount: spriteCount,
    secondarySpriteCount: secondarySpriteCount,
    sprite0OnNextLine: sprite0OnNextLine,
    sprite0OnCurrentLine: sprite0OnCurrentLine,
    oam2Address: _oam2Address,
    oam2Frozen: _oam2Frozen,
    oamCorruptionSeed: oamCorruptionSeed,
    decay: decay,
    decayRefreshedAt: decayRefreshedAt,
    spriteOutputs: [
      for (var i = 0; i < _hardwareSpriteSlots; i++) _spriteOutputs[i].state,
    ],
  );

  set state(PPUState state) {
    PPUCTRL = state.PPUCTRL;
    PPUMASK = state.PPUMASK;
    PPUSTATUS = state.PPUSTATUS;
    OAMADDR = state.OAMADDR;
    OAMDATA = state.OAMDATA;
    PPUSCROLL = state.PPUSCROLL;
    PPUDATA = state.PPUDATA;
    v = state.v;
    t = state.t;
    x = state.x;
    w = state.w;
    ram.setAll(0, state.ram);
    oam.setAll(0, state.oam);
    secondaryOam.setAll(0, state.secondaryOam);
    palette.setAll(0, state.palette);
    if (state.frameBuffer case final frame?) {
      injectFrame(frame.presentedPixels);

      _frameIndicesValid = false;
    }
    consoleCycles = state.consoleCycles;
    cycles = state.cycles;
    cycle = state.cycle;
    scanline = state.scanline;
    frames = state.frames;
    _pixelBase = scanline * frameBuffer.width;
    _scanlinePhase = _phaseForScanline();
    nametableLatch = state.nametableLatch;
    patternTableHighLatch = state.patternTableHighLatch;
    patternTableLowLatch = state.patternTableLowLatch;
    attributeTableLatch = state.attributeTableLatch;
    attribute = state.attribute;

    if (state.bgWindow case final bgWindow?) {
      _bgWindow.setAll(0, bgWindow);
      _bgWindowPos = 0;
    } else {
      _rebuildWindowFromShiftRegisters(
        state.patternTableHighShift,
        state.patternTableLowShift,
        state.attributeTableHighShift,
        state.attributeTableLowShift,
        state.attribute,
      );
    }

    patternTableLow2Latch = state.patternTableLow2Latch;
    patternTableHigh2Latch = state.patternTableHigh2Latch;

    oamBuffer = state.oamBuffer;

    _resetSpriteLatches();

    _oam2Address = state.oam2Address;
    _oam2Frozen = state.oam2Frozen;
    oamCorruptionSeed = oamCorruption ? state.oamCorruptionSeed : 0;
    spriteEvalPhase = state.spriteEvalPhase;
    spriteCount = state.spriteCount;
    secondarySpriteCount = state.secondarySpriteCount;
    sprite0OnNextLine = state.sprite0OnNextLine;
    sprite0OnCurrentLine = state.sprite0OnCurrentLine;

    decay = state.decay;

    for (var bit = 0; bit < 8; bit++) {
      decayRefreshedAt[bit] = state.decayRefreshedAt[bit];
    }

    for (var i = 0; i < _hardwareSpriteSlots; i++) {
      _spriteOutputs[i].state = state.spriteOutputs[i];

      _buildSpritePixels(i);
    }

    _nmiEnabled = (PPUCTRL & 0x80) != 0;
    _bgPatternBase = (PPUCTRL_B & 1) << 12;
    _updateMaskFlags();

    _renderingAtSkipDecision = _showBackground || _showSprites;

    _rebuildPaletteLut();

    final lineStart = state.spriteOutputs.any((s) => s.counter == null);

    _spriteSkippedDot = false;
    _restartSprites(lineStart && cycle <= 256 ? 0 : _spriteX);
  }

  // we don't need a getter from this
  // ignore: avoid_setters_without_getters
  set region(Region region) {
    _region = region;

    switch (region) {
      case Region.ntsc:
        _consoleCyclesPerCycle = ntscConsoleCyclesPerCycle;
        _preRenderScanline = ntscPreRenderScanline;
      case Region.pal:
        _consoleCyclesPerCycle = palConsoleCyclesPerCycle;
        _preRenderScanline = palPreRenderScanline;
    }

    // The phase depends on _preRenderScanline; a live mid-game region
    // switch must not run a stale phase for the rest of the scanline.
    _scanlinePhase = _phaseForScanline();

    _rebuildPaletteLut();
  }

  void reset() {
    _extendedColors = false;

    consoleCycles = 0;
    cycles = 0;
    cycle = 0;
    scanline = 0;
    frames = 0;
    _scanlinePhase = _phaseForScanline();

    PPUCTRL = 0x00;
    PPUMASK = 0x00;
    PPUSTATUS = 0x00;
    OAMADDR = 0x00;
    OAMDATA = 0x00;
    PPUSCROLL = 0x00;
    PPUDATA = 0x00;

    v = 0;
    t = 0;
    x = 0;
    w = 0;

    nametableLatch = 0;
    patternTableHighLatch = 0;
    patternTableLowLatch = 0;
    patternTableHigh2Latch = 0;
    patternTableLow2Latch = 0;
    attributeTableLatch = 0;
    attribute = 0;

    _bgWindow.fillRange(0, _bgWindow.length, 0);
    _bgWindowPos = 0;

    oamBuffer = 0;

    _resetSpriteLatches();
    spriteEvalPhase = _spriteEvalDone;

    spriteCount = 0;
    secondarySpriteCount = 0;

    sprite0OnNextLine = false;
    sprite0OnCurrentLine = false;

    for (final output in _spriteOutputs) {
      output
        ..state = const SpriteOutputState(
          patternLow: 0,
          patternHigh: 0,
          attribute: 0,
          x: 0,
        )
        ..opaque = false;
    }

    ram.fillRange(0, ram.length, 0);
    oam.fillRange(0, oam.length, 0);
    secondaryOam.fillRange(0, secondaryOam.length, 0);
    palette.fillRange(0, palette.length, 0);
    _ppuBlocks.fillRange(0, _ppuBlocks.length, null);
    _fourBppBlocks.fillRange(0, _fourBppBlocks.length, null);
    _evaBlocks2bpp.fillRange(0, _evaBlocks2bpp.length, null);
    _evaBlocks4bpp.fillRange(0, _evaBlocks4bpp.length, null);

    _pixelBase = 0;

    _nmiEnabled = false;
    _bgPatternBase = 0;
    _updateMaskFlags();

    _renderingAtSkipDecision = false;
    _suppressVblank = false;

    _spriteLine.fillRange(0, 256, 0);
    _beginSpriteLine();

    decay = 0;
    decayRefreshedAt.fillRange(0, 8, 0);

    bgFourBpp = false;
    spriteFourBpp = false;
    wideVideoBus = false;

    bgExtension = false;
    spriteExtension = false;
    spriteSixteenPixels = false;

    bgEvaBit2 = 0;
    vrwb = 0;

    frameBuffer.resetBuffers();

    _rebuildPaletteLut();
  }

  void softReset() {
    _writePPUCTRL(0);
    _writePPUMASK(0);

    t = 0;
    x = 0;
    w = 0;

    PPUSCROLL = 0;
    PPUDATA = 0;

    _suppressVblank = false;
  }

  int getPixelBrightness(int x, int y, {bool previousFrame = false}) {
    if (!_showBackground && !_showSprites) {
      return 0;
    }

    return frameBuffer.getPixelBrightness(x, y, previousFrame: previousFrame);
  }

  @pragma('vm:prefer-inline')
  int _foldNametableMirror(int address) {
    final masked = address & 0x3fff;

    return masked >= 0x3000 && masked < 0x3f00 ? masked & 0x2fff : masked;
  }

  @pragma('vm:prefer-inline')
  int readPpuMemory(int address, {bool updateBusAddress = true}) {
    if (updateBusAddress) {
      _updateBusAddress(address);
    }

    final maskedAddress = _foldNametableMirror(address);

    if (maskedAddress < 0x3f00) {
      if (mapperNeedsPpuReads) {
        return bus.cartridge.mapper.ppuRead(maskedAddress);
      }

      final mapping = _ppuBlocks[maskedAddress >> _ppuBlockAddressWidth];

      if (mapping != null) {
        return mapping.source[mapping.offset + (maskedAddress & _ppuBlockMask)];
      }
    }

    return bus.ppuRead(maskedAddress);
  }

  void writePpuMemory(int address, int value, {bool updateBusAddress = true}) {
    if (updateBusAddress) {
      _updateBusAddress(address);
    }

    bus.ppuWrite(_foldNametableMirror(address), value);
  }

  @pragma('vm:prefer-inline')
  void _updateBusAddress(int address) {
    if (!mapperNeedsPpuAddress) {
      return;
    }

    if (mapperNeedsOnlyA12Edges) {
      final a12 = address & 0x1000;

      if (a12 == _mapperA12) {
        return;
      }

      _mapperA12 = a12;
    }

    bus.cartridge.mapper.updatePpuAddress(address);
  }

  void resyncA12() {
    _mapperA12 = -1;
  }

  int readRegister(int address, {bool disableSideEffects = false}) {
    if (mapperNeedsExtendedPpuRegisters) {
      final register = address & 0x1f;

      if (register >= 0x10) {
        return bus.cartridge.mapper.extendedPpuRead(
          0x2000 | register,
          disableSideEffects: disableSideEffects,
        );
      }

      if (register >= 0x08) {
        return _decayValue;
      }

      return _readStockRegister(
        register,
        disableSideEffects: disableSideEffects,
      );
    }

    return _readStockRegister(
      address & 0x07,
      disableSideEffects: disableSideEffects,
    );
  }

  int _readStockRegister(int register, {bool disableSideEffects = false}) {
    return switch (register) {
      2 => _readPPUSTATUS(disableSideEffects: disableSideEffects),
      4 => _readOAMDATA(),
      7 => _readPPUDATA(disableSideEffects: disableSideEffects),
      _ => _decayValue,
    };
  }

  int _readWithDecay(int value, int mask) {
    _refreshDecay(value, mask);

    return (value & mask) | (_decayValue & ~mask & 0xff);
  }

  void _refreshDecay(int value, int mask) {
    for (var bit = 0; bit < 8; bit++) {
      final flag = 1 << bit;

      if (mask & flag == 0) {
        continue;
      }

      decay = (decay & ~flag) | (value & flag);
      decayRefreshedAt[bit] = frames;
    }
  }

  int get _decayValue {
    var value = decay;

    for (var bit = 0; bit < 8; bit++) {
      if (frames - decayRefreshedAt[bit] > _decayFrames) {
        value &= ~(1 << bit);
      }
    }

    return value & 0xff;
  }

  void writeRegister(int address, int value) {
    if (mapperNeedsExtendedPpuRegisters) {
      final register = address & 0x1f;

      if (register >= 0x10) {
        bus.cartridge.mapper.extendedPpuWrite(0x2000 | register, value);

        return;
      }

      if (register >= 0x08) {
        return;
      }

      _writeStockRegister(register, value);

      return;
    }

    _writeStockRegister(address & 0x07, value);
  }

  void _writeStockRegister(int register, int value) {
    _refreshDecay(value, 0xff);

    switch (register) {
      case 0:
        _writePPUCTRL(value);
      case 1:
        _writePPUMASK(value);
      case 3:
        OAMADDR = value;
      case 4:
        _writeOAMDATA(value);
      case 5:
        _writePPUSCROLL(value);
      case 6:
        _writePPUADDR(value);
      case 7:
        _writePPUDATA(value);
    }
  }

  void writeOAM(int offset, int value) {
    oam[(OAMADDR + offset) & 0xFF] = value;
  }

  int get currentX => cycle - 1;

  @pragma('vm:prefer-inline')
  void stepUntil(int targetCycles) {
    if (_consoleCyclesPerCycle == ntscConsoleCyclesPerCycle) {
      final delta = targetCycles - consoleCycles;

      if (delta == ntscConsoleCyclesPerCycle) {
        step();

        return;
      }

      if (delta == 2 * ntscConsoleCyclesPerCycle) {
        step();
        step();

        return;
      }

      if (delta == 3 * ntscConsoleCyclesPerCycle) {
        step();
        step();
        step();

        return;
      }
    }

    while (consoleCycles < targetCycles) {
      step();
    }
  }

  int _phaseForScanline() {
    if (scanline < 240) {
      return _visiblePhase;
    }

    if (scanline == _preRenderScanline) {
      return _preRenderPhase;
    }

    if (scanline == vblankScanline) {
      return _vblankPhase;
    }

    return _idlePhase;
  }

  void step() {
    if (_pendingDelays != 0) {
      _stepDelays();
    }

    switch (_scanlinePhase) {
      case _visiblePhase:
        _stepVisibleScanline();
      case _preRenderPhase:
        _stepPreRenderScanline();
      case _vblankPhase:
        _stepVblankLine();
    }

    _updateCounters();
  }

  @pragma('vm:prefer-inline')
  void _stepVisibleScanline() {
    final renderingActive = _showBackground || _showSprites;

    if (renderingActive) {
      if (oamCorruptionSeed != 0) {
        _corruptOam();
      }

      if (cycle >= 1 && cycle <= 256) {
        if (cycle <= 64) {
          _clearSecondaryOam();
        } else {
          _evaluateSpriteRange();
        }

        _renderPixel();
        _shiftRegisters();
        _stepFetchCycle();

        if (cycle == 256) {
          _incrementY();
        }

        return;
      }

      _evaluateSprites();

      if (cycle >= 321 && cycle <= 336) {
        // Pre-fetch for next scanline
        _shiftRegisters();
        _stepFetchCycle();
      }

      if (cycle == 257) {
        _copyHorizontalBits();
      }

      if (cycle >= 257 && cycle <= 320) {
        OAMADDR = 0x0000;
      }
    }

    // Nametable reads at cycles 337, 339 (regardless of rendering)
    if (cycle == 337 || cycle == 339) {
      readPpuMemory(_nametableAddress());

      if (cycle == 339) {
        _finishSpriteLine(renderingActive);
      }
    }

    // Cycle 0 bus address update
    if (cycle == 0 && renderingActive && (scanline > 0 || frames.isEven)) {
      _updateBusAddress(_nametableAddress());
    }
  }

  @pragma('vm:prefer-inline')
  void _stepPreRenderScanline() {
    final renderingActive = _showBackground || _showSprites;

    if (renderingActive) {
      if (oamCorruptionSeed != 0) {
        _corruptOam();
      }

      // Fetch cycles (no pixel rendering on pre-render line)
      if (cycle >= 1 && cycle <= 256) {
        _shiftRegisters();
        _stepFetchCycle();
      } else if (cycle >= 321 && cycle <= 336) {
        _shiftRegisters();
        _stepFetchCycle();
      }

      if (cycle == 256) {
        _incrementY();
      }

      if (cycle == 257) {
        _copyHorizontalBits();
      }

      // Copy vertical bits at cycles 280-304
      if (cycle >= 280 && cycle <= 304) {
        _copyVerticalBits();
      }

      _evaluateSprites();
    }

    if (renderingActive && cycle >= 257 && cycle <= 320) {
      OAMADDR = 0x0000;
    }

    // Nametable reads at cycles 337, 339 (regardless of rendering)
    if (cycle == 337 || cycle == 339) {
      readPpuMemory(_nametableAddress());

      if (cycle == 339) {
        _finishSpriteLine(renderingActive);
      }
    }

    if (cycle == 0) {
      PPUSTATUS_O = 0;
      PPUSTATUS_S = 0;
    }

    // Clear status flags at cycle 1
    if (cycle == 1) {
      PPUSTATUS_O = 0;
      PPUSTATUS_S = 0;
      PPUSTATUS_V = 0;

      _updateNmiLine();
    }
  }

  @pragma('vm:prefer-inline')
  void _updateNmiLine() {
    if (PPUSTATUS_V == 1 && _nmiEnabled) {
      bus.triggerNmi();

      return;
    }

    bus.clearNmi();
  }

  @pragma('vm:prefer-inline')
  void _stepVblankLine() {
    // Set vblank flag and trigger NMI at cycle 1
    if (cycle == 1) {
      if (_suppressVblank) {
        _suppressVblank = false;
      } else {
        PPUSTATUS_V = 1;

        _updateNmiLine();
      }

      spriteCount = 0;
      secondarySpriteCount = 0;
    }

    // Cycle 0 bus address update
    if (cycle == 0) {
      _updateBusAddress(v & 0x3fff);
    }
  }

  @pragma('vm:prefer-inline')
  void _stepFetchCycle() {
    final subcycle = cycle & 7;

    switch (subcycle) {
      case 0:
        _loadShiftRegisters();
        _incrementX();
      case 1:
        _fetchNametable();
      case 3:
        _fetchAttributeTable();
      case 5:
        _fetchPatternTableLow();
      case 7:
        _fetchPatternTableHigh();
    }
  }

  int _readPPUSTATUS({bool disableSideEffects = false}) {
    final value = PPUSTATUS;

    if (disableSideEffects) {
      return (value & 0xe0) | (_decayValue & 0x1f);
    }

    PPUSTATUS_V = 0;
    w = 0;

    if (scanline == vblankScanline && cycle == 1) {
      _suppressVblank = true;
    }

    _updateNmiLine();

    return _readWithDecay(value, 0xe0);
  }

  int _readOAMDATA() {
    if ((_showBackground || _showSprites) && scanline < 240) {
      return _readWithDecay(_oamBusDuringRendering, 0xff);
    }

    final value = oam[OAMADDR];

    final driven = !mapperNeedsExtendedPpuRegisters && OAMADDR & 0x3 == 2
        ? value & 0xe3
        : value;

    return _readWithDecay(driven, 0xff);
  }

  /// While rendering, $2004 shows whatever sprite evaluation has on its bus.
  int get _oamBusDuringRendering {
    final dot = cycle - 1;

    if (dot >= 1 && dot <= 64) {
      return 0xff;
    }

    if (dot >= 65 && dot <= 256) {
      return oamBuffer;
    }

    if (dot >= 257 && dot <= 320) {
      final subcycle = dot - 257;
      final byte = subcycle & 0x7;

      return secondaryOam[(subcycle >> 3) << 2 | (byte > 3 ? 3 : byte)];
    }

    return secondaryOam[_oam2Address];
  }

  int _readPPUDATA({bool disableSideEffects = false}) {
    final address = v & 0x3fff;
    final isPalette = address >= 0x3f00;

    // return buffer from last read
    var value = PPUDATA;

    if (isPalette) {
      // Palette data comes back directly, while the buffer picks up the
      // nametable byte that sits underneath the palette on the PPU bus.
      value = readPpuMemory(address, updateBusAddress: !disableSideEffects);

      if (PPUMASK_Gr == 1) {
        value &= 0x30;
      }

      if (!disableSideEffects) {
        _startDataRead(address & 0x2fff);
      }
    } else if (!disableSideEffects) {
      _startDataRead(address);
    }

    if (disableSideEffects) {
      return value;
    }

    return _readWithDecay(value, isPalette ? 0x3f : 0xff);
  }

  void _startDataRead(int address) {
    if (_isRenderingLine && !_extendedFetches) {
      _dataReadAddress = address;
      _dataReadDelay = _dataReadLatency;
      _pendingDelays = 1;

      return;
    }

    PPUDATA = _readPpuData(address);

    _incrementAfterPpuData();
  }

  bool get _extendedFetches =>
      bgFourBpp || spriteFourBpp || bgExtension || spriteExtension;

  void _stepDelays() {
    if (_dataReadDelay != 0 && --_dataReadDelay == 0) {
      _resolveDataRead();
    }

    if (_maskDelay != 0 && --_maskDelay == 0) {
      _applyMaskWrite();
    }

    if (_vUpdateDelay != 0 && --_vUpdateDelay == 0) {
      _applyPendingV();
    }

    _pendingDelays = _dataReadDelay | _maskDelay | _vUpdateDelay;
  }

  void _resolveDataRead() {
    _fillReadBuffer(cycle == 0 ? 340 : cycle - 1);

    _incrementAfterPpuData();
  }

  void _fillReadBuffer(int dot) {
    if (!_isRenderingLine) {
      PPUDATA = _readPpuData(_dataReadAddress);

      return;
    }

    if (dot.isEven) {
      PPUDATA = _fetchDataAt(dot);

      return;
    }

    final latch = _fetchDataAt(dot - 1);
    final value = readPpuMemory((_fetchAddressAt(dot) & 0x3f00) | latch);

    PPUDATA = value;

    _replaceBackgroundFetch(dot, value);
  }

  int _fetchAddressAt(int dot) {
    if (dot >= 257 && dot <= 320) {
      return switch ((dot - 257) & 7) {
        0 => _spriteNametableAddress,
        2 => _nametableAddress(),
        4 => _spritePatternLowAddress,
        _ => _spritePatternHighAddress,
      };
    }

    if (dot > 336) {
      return _nametableAddress();
    }

    return switch (dot & 7) {
      1 => _nametableAddress(),
      3 => _attributeAddress(),
      5 => _backgroundPatternAddress(),
      _ => _backgroundPatternAddress() + 8,
    };
  }

  int _fetchDataAt(int dot) {
    final latchDot = dot == 0 ? 339 : dot - 1;

    if (latchDot >= 257 && latchDot <= 320) {
      return switch ((latchDot - 257) & 7) {
        0 => _peekPpuMemory(_spriteNametableAddress),
        2 => _peekPpuMemory(_nametableAddress()),
        4 => _spritePatternLowData,
        _ => _spritePatternHighData,
      };
    }

    if (latchDot > 336) {
      return _peekPpuMemory(_nametableAddress());
    }

    return switch (latchDot & 7) {
      1 => nametableLatch,
      3 => _peekPpuMemory(_attributeAddress()),
      5 => patternTableLowLatch,
      _ => patternTableHighLatch,
    };
  }

  int _backgroundPatternAddress() =>
      _bgPatternBase | (nametableLatch << 4) | ((v >> 12) & 0x7);

  int _peekPpuMemory(int address) {
    final maskedAddress = _foldNametableMirror(address);

    if (maskedAddress < 0x3f00) {
      if (mapperNeedsPpuReads) {
        return bus.cartridge.mapper.ppuRead(
          maskedAddress,
          disableSideEffects: true,
        );
      }

      final mapping = _ppuBlocks[maskedAddress >> _ppuBlockAddressWidth];

      if (mapping != null) {
        return mapping.source[mapping.offset + (maskedAddress & _ppuBlockMask)];
      }
    }

    return bus.ppuRead(maskedAddress, disableSideEffects: true);
  }

  void _replaceBackgroundFetch(int dot, int value) {
    if (dot > 256 && dot < 321 || dot > 336) {
      return;
    }

    switch (dot & 7) {
      case 1:
        nametableLatch = value;
      case 3:
        attributeTableLatch = _attributeQuadrant(value);
      case 5:
        patternTableLowLatch = value;
      case 7:
        patternTableHighLatch = value;
    }
  }

  int _readPpuData(int address) {
    final masked = address & 0x3fff;

    if ((bgExtension || spriteExtension) && masked < 0x2000) {
      _updateBusAddress(masked);

      return readEva2bpp(vrwb, masked);
    }

    return readPpuMemory(address);
  }

  void _writePPUCTRL(int value) {
    PPUCTRL = value;

    _nmiEnabled = (value & 0x80) != 0;

    _updateNmiLine();

    t = (t & 0xF3FF) | (PPUCTRL_N << 10);

    // cache pattern table bases (<< 12)
    _bgPatternBase = (PPUCTRL_B & 1) << 12;
  }

  void _writePPUMASK(int value) {
    PPUMASK = value;

    // The rendering switches reach the rest of the PPU a dot late
    _maskDelay = _maskLatency;
    _pendingDelays = 1;

    _rebuildPaletteLut();
  }

  void _applyMaskWrite() {
    final wasRendering = _showBackground || _showSprites;

    final spriteX = _spriteX;

    _advanceSprites(spriteX);

    _updateMaskFlags();

    if (wasRendering != (_showBackground || _showSprites)) {
      _restartSprites(spriteX);
    }

    if (wasRendering && oamCorruption && !_showBackground && !_showSprites) {
      _seedOamCorruption();
    }
  }

  void _seedOamCorruption() {
    if (scanline >= 240 && scanline != _preRenderScanline) {
      return;
    }

    final seed = cycle > 65 && cycle <= 257
        ? (_oam2Address + 3) & 0x1c
        : _oam2Address;

    if (seed != 0) {
      oamCorruptionSeed = seed;
    }
  }

  void _corruptOam() {
    final seed = oamCorruptionSeed;

    oamCorruptionSeed = 0;

    oam.setRange(seed << 3, (seed << 3) + 8, oam);
    secondaryOam[seed] = secondaryOam[0];
  }

  void _updateMaskFlags() {
    _showLeftBackground = (PPUMASK & 0x02) != 0;
    _showLeftSprites = (PPUMASK & 0x04) != 0;
    _showBackground = (PPUMASK & 0x08) != 0;
    _showSprites = (PPUMASK & 0x10) != 0;
  }

  void _writeOAMDATA(int value) {
    if (_isRenderingLine) {
      OAMADDR = (OAMADDR + 4) & 0xfc;

      return;
    }

    oam[OAMADDR] = value;

    OAMADDR = (OAMADDR + 1) & 0xff;
  }

  void _writePPUSCROLL(int value) {
    PPUSCROLL = value;

    if (w == 0) {
      // t: ....... ...ABCDE <- d: ABCDE...
      t = (t & 0xFFE0) | (value >> 3);
      // x:              FGH <- d: .....FGH
      x = value & 0x07;
    } else {
      // t: FGH..AB CDE..... <- d: ABCDEFGH
      t = (t & 0xc1f) | ((value & 0xF8) << 2) | ((value & 0x07) << 12);
    }

    w = 1 - w;
  }

  void _writePPUADDR(int value) {
    if (w == 0) {
      // t: .CDEFGH ........ <- d: ..CDEFGH
      // t: Z...... ........ <- 0 (bit Z is cleared)
      t = (t & 0x00FF) | ((value & 0x3F) << 8);
    } else {
      // t: ....... ABCDEFGH <- d: ABCDEFGH
      t = (t & 0xFF00) | value;

      if (_isRenderingLine && !_extendedFetches) {
        _pendingV = t;
        _vUpdateDelay = _vUpdateLatency;
        _pendingDelays = 1;
      } else {
        v = t;

        _updateBusAddress(v);
      }
    }

    w = 1 - w;
  }

  void _applyPendingV() {
    final latched = _isRenderingLine ? _latchedBackgroundAddress() : -1;

    v = _pendingV;

    _updateBusAddress(v);

    if (latched >= 0) {
      _readHybridAddress(latched);
    }
  }

  int _latchedBackgroundAddress() {
    if (cycle < 2 || cycle > 256 && cycle < 322 || cycle > 336) {
      return -1;
    }

    return switch (cycle & 7) {
      2 => _nametableAddress(),
      4 => _attributeAddress(),
      _ => -1,
    };
  }

  void _readHybridAddress(int latched) {
    final phase = cycle & 7;
    final high = phase == 2 ? _nametableAddress() : _attributeAddress();
    final value = readPpuMemory((high & 0x3f00) | (latched & 0xff));

    if (phase == 2) {
      nametableLatch = value;

      return;
    }

    attributeTableLatch = _attributeQuadrant(value);
  }

  void _writePPUDATA(int value) {
    writePpuMemory(v & 0x3fff, value);

    _incrementAfterPpuData();
  }

  bool get _isRenderingLine =>
      (_showBackground || _showSprites) &&
      (scanline < 240 || scanline == _preRenderScanline);

  void _incrementAfterPpuData() {
    if (_isRenderingLine) {
      _incrementX();
      _incrementY();
    } else {
      v = (v + (PPUCTRL_I == 0 ? 1 : 32)) & 0x7fff;
    }

    _updateBusAddress(v & 0x3fff);
  }

  @pragma('vm:prefer-inline')
  void _updateCounters() {
    consoleCycles += _consoleCyclesPerCycle;
    cycles++;
    cycle++;

    if (cycle < 339) {
      return;
    }

    if (scanline == _preRenderScanline && cycle == 339) {
      // Sampled from the register itself, ahead of the mask latency
      _renderingAtSkipDecision = PPUMASK & 0x18 != 0;
    }

    if (scanline == _preRenderScanline &&
        cycle == 340 &&
        frames.isOdd &&
        _renderingAtSkipDecision) {
      scanline = 0;
      cycle = 0;
      frames++;

      _pixelBase = 0;
      _scanlinePhase = _phaseForScanline();

      _beginSpriteLine(afterSkippedDot: true);

      return;
    }

    if (cycle > 340) {
      cycle = 0;
      scanline++;

      _pixelBase = scanline * frameBuffer.width;
      _scanlinePhase = _phaseForScanline();

      if (scanline > _preRenderScanline) {
        scanline = 0;
        frames++;

        _pixelBase = 0;
        _scanlinePhase = _phaseForScanline();
      }

      _beginSpriteLine();
    }
  }

  @pragma('vm:prefer-inline')
  void _loadShiftRegisters() {
    // Slide the window by the number of shifts since it was last
    // rebuilt, then decode the newly fetched latches into the
    // next-tile slots.
    final slide = _bgWindowPos;

    if (slide == 8) {
      _bgWindowWords[0] = _bgWindowWords[2];
      _bgWindowWords[1] = _bgWindowWords[3];
    } else {
      for (var i = 0; i < 8; i++) {
        final from = i + slide;

        _bgWindow[i] = from < 16 ? _bgWindow[from] : _bgSerialIn;
      }
    }

    final low = patternTableLowLatch;
    final high = patternTableHighLatch;

    if (bgFourBpp) {
      final low2 = patternTableLow2Latch;
      final high2 = patternTableHigh2Latch;
      final attrBits = bgExtension ? 0 : attributeTableLatch << 2;

      for (var i = 0; i < 8; i++) {
        final shift = 7 - i;
        final pattern =
            ((high2 >> shift) & 0x1) << 6 |
            ((low2 >> shift) & 0x1) << 5 |
            ((high >> shift) & 0x1) << 1 |
            ((low >> shift) & 0x1);

        _bgWindow[8 + i] = pattern == 0 ? 0 : attrBits | pattern;
      }
    } else {
      final attrBits = bgExtension ? 0 : attributeTableLatch << 2;

      _bgWindowWords[2] = _decodePatternWord(
        _patternSpreadLeft[low] | _patternSpreadLeft[high] << 1,
        attrBits,
      );
      _bgWindowWords[3] = _decodePatternWord(
        _patternSpreadRight[low] | _patternSpreadRight[high] << 1,
        attrBits,
      );
    }

    _bgWindowPos = 0;

    attribute = attributeTableLatch;
  }

  @pragma('vm:prefer-inline')
  int _decodePatternWord(int patterns, int attrBits) {
    final opaque = (patterns | patterns >> 1) & 0x01010101;

    return patterns | opaque * attrBits;
  }

  Uint8List _normalizedWindow() {
    final window = Uint8List(16);

    for (var i = 0; i < 16; i++) {
      final from = i + _bgWindowPos;

      window[i] = from < 16 ? _bgWindow[from] : _bgSerialIn;
    }

    return window;
  }

  void _rebuildWindowFromShiftRegisters(
    int patternHigh,
    int patternLow,
    int attributeHigh,
    int attributeLow,
    int attributeLatchValue,
  ) {
    for (var i = 0; i < 16; i++) {
      final shift = 15 - i;
      final pattern =
          ((patternHigh >> shift) & 0x1) << 1 | ((patternLow >> shift) & 0x1);

      int attrBits;

      if (i < 8) {
        final attrShift = 7 - i;

        attrBits = bgExtension
            ? 0
            : (((attributeHigh >> attrShift) & 0x1) << 3) |
                  (((attributeLow >> attrShift) & 0x1) << 2);
      } else {
        attrBits = bgExtension ? 0 : (attributeLatchValue & 0x3) << 2;
      }

      _bgWindow[i] = pattern == 0 ? 0 : attrBits | pattern;
    }

    _bgWindowPos = 0;
  }

  @pragma('vm:prefer-inline')
  void _renderPixel() {
    final color = _getPixelColor();

    // Use precomputed final RGB color for this palette index (with mirroring)
    final entry = color & 0x7f;

    frameBuffer.setPixelWithBase(_pixelBase, currentX, _paletteLut[entry]);

    _drawingIndices[_pixelBase + currentX] = _paletteIndexLut[entry];
  }

  @pragma('vm:prefer-inline')
  int _getPixelColor() {
    if (!_showBackground && !_showSprites) {
      return 0;
    }

    final backgroundColor = _getBackgroundPixelColor();

    if (!_showSprites) {
      return backgroundColor;
    }

    final spriteColor = _getSpritePixelColor(backgroundColor);

    // if the sprite color is selected, bit 4 is set
    final spriteColorValue = spriteColor | 0x10;

    if (!_showBackground) {
      return spriteColorValue;
    }

    if (backgroundColor == 0) {
      return spriteColorValue;
    }

    if (spriteColor == 0) {
      return backgroundColor;
    }

    final spritePriority = spriteColor & 0x10;

    if (spritePriority > 0) {
      return backgroundColor;
    }

    return spriteColorValue;
  }

  @pragma('vm:prefer-inline')
  int _getBackgroundPixelColor() {
    if (!_showBackground) {
      return 0;
    }

    if (!_showLeftBackground && currentX < 8) {
      return 0;
    }

    final slot = _bgWindowPos + x;

    return slot < 16 ? _bgWindow[slot] : _bgSerialIn;
  }

  int get _bgSerialIn => bgFourBpp ? 0 : (attributeTableLatch & 0x3) << 2 | 2;

  @pragma('vm:prefer-inline')
  int _getSpritePixelColor(int backgroundColor) {
    if (!_showLeftSprites && currentX < 8) {
      return 0;
    }

    final entry = _spriteLine[currentX];

    if (entry == 0) {
      return 0;
    }

    // sprite 0 hit detection
    if (sprite0OnCurrentLine &&
        entry & 0x80 != 0 &&
        currentX < 255 &&
        backgroundColor != 0) {
      PPUSTATUS_S = 1;
    }

    return entry & 0x7f;
  }

  @pragma('vm:prefer-inline')
  void _shiftRegisters() {
    _bgWindowPos++;
  }

  @pragma('vm:prefer-inline')
  void _fetchNametable() {
    nametableLatch = readPpuMemory(_nametableAddress());
  }

  @pragma('vm:prefer-inline')
  int _nametableAddress() => 0x2000 | ((v >> 10) & 0x3) << 10 | (v & 0x3ff);

  @pragma('vm:prefer-inline')
  void _fetchAttributeTable() {
    final coarseX = v & 0x1c;
    final coarseY = (v >> 5) & 0x1c;
    final nametable = (v >> 10) & 0x3;

    final address =
        0x23c0 | (nametable << 10) | (coarseY << 1) | (coarseX >> 2);

    attributeTableLatch = _attributeQuadrant(readPpuMemory(address));
  }

  @pragma('vm:prefer-inline')
  int _attributeQuadrant(int value) {
    // attribute table byte layout: DDCCBBAA
    // quadrants A, B, C, D = Top Left, Top Right, Bottom Left, Bottom Right
    // each quadrant covers 2x2 tiles
    // => we select the quadrant using bit 2 of the tile x and y coordinates

    // result is 0, 2, 4, or 6
    // this is the location of the low bit of the quadrant in the fetched byte
    final quadrantShift = ((v >> 4) & 0x4) | (v & 0x2);

    return (value >> quadrantShift) & 0x03;
  }

  @pragma('vm:prefer-inline')
  int _attributeAddress() {
    final address =
        0x23c0 |
        (v_nametable << 10) |
        ((v_coarseY & 0x1C) << 1) | // we select the attribute table
        ((v_coarseX & 0x1C) >> 2); // using bits 2..4 of the tile x and y

    return address;
  }

  @pragma('vm:prefer-inline')
  int _fourBppAddress(int address, int planeHi) => wideVideoBus
      ? fourBppWideAddress(address, planeHi)
      : fourBppPlanarAddress(address, planeHi);

  @pragma('vm:prefer-inline')
  void _fetchPatternTableLow() {
    final fineY = (v >> 12) & 0x7;
    final address = _bgPatternBase | (nametableLatch << 4) | fineY;

    if (bgExtension) {
      _updateBusAddress(address);

      final eva = attributeTableLatch | (bgEvaBit2 << 2);

      if (bgFourBpp) {
        patternTableLowLatch = readEva4bpp(eva, _fourBppAddress(address, 0));
        patternTableLow2Latch = readEva4bpp(eva, _fourBppAddress(address, 1));
      } else {
        patternTableLowLatch = readEva2bpp(eva, address);
      }

      return;
    }

    if (bgFourBpp) {
      _updateBusAddress(address);

      patternTableLowLatch = readFourBpp(_fourBppAddress(address, 0));
      patternTableLow2Latch = readFourBpp(_fourBppAddress(address, 1));

      return;
    }

    patternTableLowLatch = readPpuMemory(address);
  }

  @pragma('vm:prefer-inline')
  void _fetchPatternTableHigh() {
    final fineY = (v >> 12) & 0x7;
    final address = _bgPatternBase | (nametableLatch << 4) | (fineY + 8);

    if (bgExtension) {
      _updateBusAddress(address);

      final eva = attributeTableLatch | (bgEvaBit2 << 2);

      if (bgFourBpp) {
        patternTableHighLatch = readEva4bpp(eva, _fourBppAddress(address, 0));
        patternTableHigh2Latch = readEva4bpp(eva, _fourBppAddress(address, 1));
      } else {
        patternTableHighLatch = readEva2bpp(eva, address);
      }

      return;
    }

    if (bgFourBpp) {
      _updateBusAddress(address);

      patternTableHighLatch = readFourBpp(_fourBppAddress(address, 0));
      patternTableHigh2Latch = readFourBpp(_fourBppAddress(address, 1));

      return;
    }

    patternTableHighLatch = readPpuMemory(address);
  }

  @pragma('vm:prefer-inline')
  void _incrementX() {
    if (v_coarseX == 31) {
      v_coarseX = 0;
      v_nametableX = 1 - v_nametableX;
    } else {
      v_coarseX++;
    }
  }

  @pragma('vm:prefer-inline')
  void _incrementY() {
    if (v_fineY < 7) {
      v_fineY++;

      return;
    }

    v_fineY = 0;

    if (v_coarseY == 29) {
      v_coarseY = 0;
      v_nametableY = 1 - v_nametableY;
    } else if (v_coarseY == 31) {
      v_coarseY = 0;
    } else {
      v_coarseY++;
    }
  }

  @pragma('vm:prefer-inline')
  void _copyHorizontalBits() {
    v_coarseX = t_coarseX;
    v_nametableX = t_nametableX;
  }

  @pragma('vm:prefer-inline')
  void _copyVerticalBits() {
    v_coarseY = t_coarseY;
    v_fineY = t_fineY;
    v_nametableY = t_nametableY;
  }

  @pragma('vm:prefer-inline')
  void _evaluateSprites() {
    // Cycle ranges: 1-64 clear, 65-256 evaluate, 257-320 fetch
    if (cycle <= 64) {
      if (cycle >= 1) {
        _clearSecondaryOam();
      }
    } else if (cycle <= 256) {
      _evaluateSpriteRange();
    } else if (cycle <= 320) {
      _fetchSprites();
    } else if (cycle == 339) {
      _oam2Frozen = false;
    }
  }

  @pragma('vm:prefer-inline')
  void _advanceOam2() {
    if (_oam2Frozen) {
      return;
    }

    _oam2Address = (_oam2Address + 1) & 0x1f;
    _oam2Frozen = _oam2Address == 0;
  }

  @pragma('vm:prefer-inline')
  void _clearSecondaryOam() {
    // Cycles 1-64: Clear secondary OAM on odd cycles
    if (cycle & 1 == 1) {
      secondaryOam[_oam2Address] = 0xff;

      _advanceOam2();

      if (cycle == 63) {
        _oam2Address = 0;
        _oam2Frozen = false;
      }
    }
  }

  @pragma('vm:prefer-inline')
  void _evaluateSpriteRange() {
    if (cycle == 65) {
      sprite0OnNextLine = false;
      secondarySpriteCount = 0;
      spriteEvalPhase = _spriteEvalY;
      _extraSpriteStart = 0x100;
      _resetSpriteEvaluationRange();
    }

    if (cycle & 1 == 1) {
      oamBuffer = _readOam(OAMADDR);

      if (cycle == 255) {
        _oam2Frozen = false;
      }

      return;
    }

    switch (spriteEvalPhase) {
      case _spriteEvalY:
        _judgeSpriteY();
      case >= _spriteEvalCopy1 && <= _spriteEvalCopy3:
        _copySpriteByte();
      case _spriteEvalScan0:
        _scanForOverflow();
      case > _spriteEvalScan0 && <= _spriteEvalOverflowEnd:
        _finishOverflow();
      case _spriteEvalDone:
        _idleAfterEvaluation();
    }
  }

  /// Bits 2-4 of the attribute byte do not exist in OAM.
  @pragma('vm:prefer-inline')
  int _readOam(int address) {
    final value = oam[address];

    if (address & 0x3 == 2 && !mapperNeedsExtendedPpuRegisters) {
      return value & 0xe3;
    }

    return value;
  }

  /// With nothing left to copy, secondary OAM writes turn into reads of the
  /// slot a copy would go to.
  @pragma('vm:prefer-inline')
  int get _idleSecondaryOam => secondaryOam[_oam2Address];

  void _judgeSpriteY() {
    // The Y lands in the next free slot whether it is in range or not.
    secondaryOam[_oam2Address] = oamBuffer;

    if (!_spriteVisibleOnScanline(oamBuffer)) {
      OAMADDR = (OAMADDR + 4) & 0xfc;
      spriteEvalPhase = OAMADDR == 0 ? _spriteEvalDone : _spriteEvalY;

      return;
    }

    // Whatever is evaluated first is "sprite 0", even if a $2003 write
    // moved the start away from OAM index 0.
    if (cycle == 66) {
      sprite0OnNextLine = true;
    }

    _advanceOam2();

    OAMADDR = (OAMADDR + 1) & 0xff;
    spriteEvalPhase = _spriteEvalCopy1;
  }

  void _copySpriteByte() {
    secondaryOam[_oam2Address] = oamBuffer;

    _advanceOam2();

    OAMADDR = (OAMADDR + 1) & 0xff;

    if (spriteEvalPhase < _spriteEvalCopy3) {
      spriteEvalPhase++;

      return;
    }

    // The range comparison also runs on the X byte; failing it realigns a
    // misaligned OAMADDR.
    if (!_spriteVisibleOnScanline(oamBuffer)) {
      OAMADDR &= 0xfc;
    }

    secondarySpriteCount++;

    if (OAMADDR < 4) {
      spriteEvalPhase = _spriteEvalDone;
    } else if (_oam2Frozen) {
      _extraSpriteStart = (OAMADDR + 3) & 0x1fc;
      spriteEvalPhase = _spriteEvalScan0;
    } else {
      spriteEvalPhase = _spriteEvalY;
    }
  }

  void _scanForOverflow() {
    final value = oamBuffer;

    oamBuffer = _idleSecondaryOam;

    if (_spriteVisibleOnScanline(value)) {
      PPUSTATUS_O = 1;
      OAMADDR = (OAMADDR + 1) & 0xff;
      spriteEvalPhase++;

      return;
    }

    // Hardware bug: the byte index advances together with the sprite index,
    // without carrying into it
    final next = (OAMADDR + 4) & 0xfc;

    OAMADDR = next | ((OAMADDR + 1) & 0x03);

    if (next == 0) {
      spriteEvalPhase = _spriteEvalDone;
    }
  }

  void _finishOverflow() {
    oamBuffer = _idleSecondaryOam;
    OAMADDR = (OAMADDR + 1) & 0xff;

    if (spriteEvalPhase < _spriteEvalOverflowEnd) {
      spriteEvalPhase++;

      return;
    }

    OAMADDR &= 0xfc;
    spriteEvalPhase = _spriteEvalDone;
  }

  void _idleAfterEvaluation() {
    oamBuffer = _idleSecondaryOam;
    OAMADDR = (OAMADDR + 4) & 0xff;
  }

  @pragma('vm:prefer-inline')
  void _fetchSprites() {
    // Cycles 257-320: Sprite fetch
    if (cycle == 257) {
      _advanceSprites(256);

      spriteCount = scanline == _preRenderScanline ? 8 : secondarySpriteCount;
      _spriteSlotCount = _hardwareSpriteSlots;

      // Only a fetch phase that starts with rendering on rewinds the address
      if (!_oam2Frozen) {
        _oam2Address = 0;
      }
    }

    final subcycle = cycle - 257;
    final sprite = subcycle >> 3;

    switch (subcycle & 0x7) {
      case 0:
        _spriteNametableAddress = _nametableAddress();

        readPpuMemory(_spriteNametableAddress);

        _fetchedSpriteY = secondaryOam[_oam2Address];
        _advanceOam2();
      case 1:
        _fetchedSpriteTile = secondaryOam[_oam2Address];
        _advanceOam2();
      case 2:
        readPpuMemory(_nametableAddress());

        _spriteOutputs[sprite].attribute = secondaryOam[_oam2Address];
        _advanceOam2();
      case 3:
        final x = secondaryOam[_oam2Address];

        _spriteOutputs[sprite]
          ..x = x
          ..counter = x;
      case 4:
        _loadSprite(sprite, _fetchedSpriteY, _fetchedSpriteTile);
      case 7:
        _advanceOam2();

        if (sprite == 7 && removeSpriteLimit) {
          _loadExtraSprites();
        }
    }
  }

  void _loadExtraSprites() {
    var slot = _hardwareSpriteSlots;

    for (var address = _extraSpriteStart; address < 0x100; address += 4) {
      final spriteY = oam[address];

      if (!_spriteVisibleOnScanline(spriteY)) {
        continue;
      }

      final x = oam[address + 3];

      _spriteOutputs[slot]
        ..attribute = _readOam(address + 2)
        ..x = x
        ..counter = x;

      _loadSprite(slot, spriteY, oam[address + 1], peek: true);

      slot++;
    }

    _spriteSlotCount = slot;
  }

  int get _spriteX {
    if (cycle == 0 || (scanline >= 240 && scanline != _preRenderScanline)) {
      return 0;
    }

    return cycle > 256 ? 256 : cycle - 1;
  }

  void _beginSpriteLine({bool afterSkippedDot = false}) {
    _spriteSkippedDot = afterSkippedDot;

    _restartSprites(0);
  }

  void _restartSprites(int x) {
    _spriteSyncX = x;
    _spriteSyncRendering = _showBackground || _showSprites;

    if (_spriteSyncRendering && scanline < 240) {
      _rasterizeSprites(x);
    }
  }

  void _advanceSprites(int x) {
    var dots = x - _spriteSyncX;

    if (dots <= 0) {
      return;
    }

    _spriteSyncX = x;

    final rendering = _spriteSyncRendering;
    final slots = _spriteSlotCount;

    if (_spriteSkippedDot) {
      _spriteSkippedDot = false;

      for (var i = 0; i < slots; i++) {
        final output = _spriteOutputs[i];

        if (rendering && output.shifted < 16) {
          output.shifted++;
        }

        if (output.counter > 0) {
          output.counter--;
        }
      }

      dots--;
    }

    for (var i = 0; i < slots; i++) {
      final output = _spriteOutputs[i];

      if (!output.opaque) {
        continue;
      }

      final counter = output.counter;

      if (counter >= dots) {
        output.counter = counter - dots;

        continue;
      }

      output.counter = 0;

      if (rendering) {
        final shifted = output.shifted + dots - counter;

        output.shifted = shifted > 16 ? 16 : shifted;
      }
    }
  }

  void _finishSpriteLine(bool rendering) {
    _advanceSprites(256);

    sprite0OnCurrentLine = sprite0OnNextLine;

    if (rendering) {
      return;
    }

    _spriteSlotCount = _hardwareSpriteSlots;

    for (var i = 0; i < _hardwareSpriteSlots; i++) {
      _spriteOutputs[i].counter = 0;
    }
  }

  void _rasterizeSprites(int fromX) {
    _spriteLine.setRange(fromX, 256, _blankSpriteLine, fromX);

    for (var i = _spriteSlotCount - 1; i >= 0; i--) {
      final output = _spriteOutputs[i];

      if (!output.opaque) {
        continue;
      }

      final pixels = output.pixels;
      final width = output.width;

      var shifted = output.shifted;
      var x = fromX + output.counter;

      if (_spriteSkippedDot && x > fromX && shifted < width) {
        final pixel = pixels[shifted++];

        if (pixel != 0) {
          _spriteLine[fromX] = pixel;
        }
      }

      for (; shifted < width && x < 256; shifted++, x++) {
        final pixel = pixels[shifted];

        if (pixel != 0) {
          _spriteLine[x] = pixel;
        }
      }
    }
  }

  void _buildSpritePixels(int sprite) {
    final output = _spriteOutputs[sprite];
    final patternLow = output.patternLow;
    final patternHigh = output.patternHigh;
    final patternLow2 = output.patternLow2;
    final patternHigh2 = output.patternHigh2;

    output.opaque =
        (patternLow | patternHigh | patternLow2 | patternHigh2) != 0;

    if (!output.opaque) {
      return;
    }

    final pixels = output.pixels;
    final fourBpp = spriteFourBpp;
    final attribute = output.attribute;
    final flipH = (attribute >> 6) & 1;
    final priorityBit = ((attribute >> 5) & 1) << 4;
    final sixteenPixels = fourBpp && spriteSixteenPixels;
    final attrBits = (attribute & 0x3) << 2;
    final sprite0Bit = sprite == 0 ? 0x80 : 0;
    final base = priorityBit | attrBits | sprite0Bit;

    final width = sixteenPixels ? 16 : 8;

    output.width = width;

    for (var xOffset = 0; xOffset < width; xOffset++) {
      int pattern;

      if (sixteenPixels) {
        final half = (flipH == 1 ? 15 - xOffset : xOffset) >> 3;
        final fineX = flipH == 1 ? xOffset & 0x7 : 7 - (xOffset & 0x7);
        final low = half == 0 ? patternLow : patternLow2;
        final high = half == 0 ? patternHigh : patternHigh2;

        pattern = (((high >> fineX) & 1) << 1) | (low >> fineX) & 1;
      } else {
        final fineX = flipH == 1 ? xOffset : 7 - xOffset;

        pattern =
            (((patternHigh >> fineX) & 1) << 1) | (patternLow >> fineX) & 1;

        if (fourBpp) {
          pattern |=
              (((patternHigh2 >> fineX) & 1) << 6) |
              (((patternLow2 >> fineX) & 1) << 5);
        }
      }

      pixels[xOffset] = pattern == 0 ? 0 : base | pattern;
    }
  }

  void _resetSpriteEvaluationRange() {
    if (scanline == _preRenderScanline) {
      _spriteRangeMinY = 0x100;

      return;
    }

    final spriteHeight = PPUCTRL_H == 0 ? 8 : 16;

    _spriteRangeMinY = scanline - spriteHeight + 1;
  }

  bool _spriteVisibleOnScanline(int spriteY) {
    return spriteY <= scanline && spriteY >= _spriteRangeMinY;
  }

  void _loadSprite(
    int sprite,
    int spriteY,
    int tileIndex, {
    bool peek = false,
  }) {
    _loadSpritePatterns(sprite, spriteY, tileIndex, peek: peek);

    // The range check runs again during the fetch, with the sprite height
    // of that moment, and a sprite failing it loads no pixels.
    final yOffset = (scanline & 0xff) - spriteY;
    final height = PPUCTRL_H == 1 ? 16 : 8;

    final output = _spriteOutputs[sprite]..shifted = 0;

    if (yOffset < 0 || yOffset >= height) {
      output
        ..patternLow = 0
        ..patternHigh = 0
        ..patternLow2 = 0
        ..patternHigh2 = 0;
    }

    _buildSpritePixels(sprite);
  }

  void _loadSpritePatterns(
    int sprite,
    int spriteY,
    int tileIndex, {
    required bool peek,
  }) {
    final bigSprites = PPUCTRL_H == 1;
    final attribute = _spriteOutputs[sprite].attribute;
    final flipV = (attribute >> 7) > 0;

    // The comparison only has 8 bits, so the pre-render line counts as 5
    final yOffset = ((scanline & 0xff) - spriteY) & (bigSprites ? 0xf : 0x7);
    final fineY = flipV ? (bigSprites ? 15 : 7) - yOffset : yOffset;

    final isBigSpriteSecondTile = yOffset < 8;
    final bigSpriteOffset = isBigSpriteSecondTile == flipV ? 1 : 0;
    final tile = bigSprites
        ? ((tileIndex & 0xfe) + bigSpriteOffset)
        : tileIndex;

    final patternTable = bigSprites ? (tileIndex & 1) : PPUCTRL_S;

    final base = (patternTable & 1) << 12;

    final lowAddress = base | (tile << 4) | (fineY & 0x7);
    final highAddress = lowAddress | 0x8;

    final output = _spriteOutputs[sprite];

    if (spriteExtension) {
      final eva = (attribute >> 2) & 0x7;

      if (!peek) {
        _updateBusAddress(lowAddress);
      }

      if (spriteFourBpp) {
        output
          ..patternLow = readEva4bpp(eva, _fourBppAddress(lowAddress, 0))
          ..patternLow2 = readEva4bpp(eva, _fourBppAddress(lowAddress, 1));
      } else {
        output.patternLow = readEva2bpp(eva, lowAddress);
      }

      if (!peek) {
        _updateBusAddress(highAddress);
      }

      if (spriteFourBpp) {
        output
          ..patternHigh = readEva4bpp(eva, _fourBppAddress(highAddress, 0))
          ..patternHigh2 = readEva4bpp(eva, _fourBppAddress(highAddress, 1));
      } else {
        output.patternHigh = readEva2bpp(eva, highAddress);
      }

      return;
    }

    if (spriteFourBpp) {
      if (!peek) {
        _updateBusAddress(lowAddress);
      }

      output
        ..patternLow = readFourBpp(_fourBppAddress(lowAddress, 0))
        ..patternLow2 = readFourBpp(_fourBppAddress(lowAddress, 1));

      if (!peek) {
        _updateBusAddress(highAddress);
      }

      output
        ..patternHigh = readFourBpp(_fourBppAddress(highAddress, 0))
        ..patternHigh2 = readFourBpp(_fourBppAddress(highAddress, 1));

      return;
    }

    if (peek) {
      output
        ..patternLow = _peekPpuMemory(lowAddress)
        ..patternHigh = _peekPpuMemory(highAddress);

      return;
    }

    output
      ..patternLow = readPpuMemory(lowAddress)
      ..patternHigh = readPpuMemory(highAddress);

    _spritePatternLowAddress = lowAddress;
    _spritePatternLowData = output.patternLow;
    _spritePatternHighAddress = highAddress;
    _spritePatternHighData = output.patternHigh;
  }

  void _rebuildPaletteLut() {
    _emphasisBase = _emphasisRow() << 6;

    final limit = extendedPalette ? 0x80 : 0x20;

    for (var i = 0; i < limit; i++) {
      final remapped = _remapPaletteIndex(i);
      final value = _computePaletteEntry(remapped);

      _setPaletteEntry(remapped, value, _computePaletteIndex(remapped));
    }
  }

  int _emphasisRow() {
    final r = PPUMASK_ER;
    final g = PPUMASK_EG;
    final b = PPUMASK_EB;

    return _region == Region.pal
        ? g | (r << 1) | (b << 2)
        : r | (g << 1) | (b << 2);
  }

  void onPaletteWrite(int index) {
    final entry = _extendedColors ? index & 0x7f : index;

    final limit = extendedPalette ? 0x80 : 0x20;

    if (entry < 0 || entry >= limit) {
      return;
    }

    final rem = _remapPaletteIndex(entry);
    final val = _computePaletteEntry(rem);

    _setPaletteEntry(rem, val, _computePaletteIndex(rem));
  }

  void injectFrame(Uint8List pixels) {
    frameBuffer.setPixels(pixels);

    _frameIndicesValid = false;
    _framePixelsInjected = true;
  }

  void presentFrame() {
    frameBuffer.swap();

    final drawn = _drawingIndices;

    _drawingIndices = _presentedIndices;
    _presentedIndices = drawn;

    _frameIndicesValid = !_framePixelsInjected && !_frameUsedExtendedColors;

    _framePixelsInjected = false;
    _frameUsedExtendedColors = _extendedColors;
  }

  void _setPaletteEntry(int index, int value, int paletteIndex) {
    if (extendedPalette) {
      _writePaletteEntry(index, value, paletteIndex);

      switch (index) {
        case 0x00:
          _writePaletteEntry(0x10, value, paletteIndex);
        case 0x04:
          _writePaletteEntry(0x14, value, paletteIndex);
        case 0x08:
          _writePaletteEntry(0x18, value, paletteIndex);
        case 0x0c:
          _writePaletteEntry(0x1c, value, paletteIndex);
      }

      return;
    }

    switch (index) {
      case 0x00:
        _writePaletteEntry(0x00, value, paletteIndex);
        _writePaletteEntry(0x10, value, paletteIndex);
      case 0x04:
        _writePaletteEntry(0x04, value, paletteIndex);
        _writePaletteEntry(0x14, value, paletteIndex);
      case 0x08:
        _writePaletteEntry(0x08, value, paletteIndex);
        _writePaletteEntry(0x18, value, paletteIndex);
      case 0x0c:
        _writePaletteEntry(0x0c, value, paletteIndex);
        _writePaletteEntry(0x1c, value, paletteIndex);
      default:
        _writePaletteEntry(index, value, paletteIndex);
    }
  }

  void _writePaletteEntry(int index, int value, int paletteIndex) {
    _paletteLut[index] = value;
    _paletteIndexLut[index] = paletteIndex;
  }

  int _computePaletteIndex(int index) {
    final greyMask = PPUMASK_Gr == 1 ? 0x30 : 0x3f;

    return _emphasisBase | (palette[index & 0x7f] & greyMask);
  }

  int _computePaletteEntry(int index) {
    if (_extendedColors) {
      final low = palette[index & 0x7f] & 0x3f;
      final high = palette[(index & 0x7f) | 0x80] & 0x3f;

      return vtPalette[low | (high << 6)];
    }

    final greyMask = PPUMASK_Gr == 1 ? 0x30 : 0x3f;

    return _systemPalette[_emphasisBase | (palette[index & 0x7f] & greyMask)];
  }

  int _remapPaletteIndex(int index) {
    if (extendedPalette) {
      return switch (index & 0xff) {
        0x10 => 0x00,
        0x14 => 0x04,
        0x18 => 0x08,
        0x1c => 0x0c,
        _ => index & 0xff,
      };
    }

    return switch (index & 0x1f) {
      0x10 => 0x00,
      0x14 => 0x04,
      0x18 => 0x08,
      0x1c => 0x0c,
      _ => index & 0x1f,
    };
  }

  void updatePpuMapping(int block, MemoryMapping? mapping) {
    if (block < 0 || block >= _ppuBlocks.length) {
      return;
    }

    _ppuBlocks[block] = mapping;
  }

  void updateFourBppMapping(int block, MemoryMapping? mapping) {
    if (block < 0 || block >= _fourBppBlocks.length) {
      return;
    }

    _fourBppBlocks[block] = mapping;
  }

  @pragma('vm:prefer-inline')
  int readFourBpp(int address) {
    final mapping = _fourBppBlocks[(address >> _ppuBlockAddressWidth) & 0xf];

    if (mapping == null) {
      return 0;
    }

    return mapping.source[mapping.offset + (address & _ppuBlockMask)];
  }

  void updateEva2bppMapping(int index, MemoryMapping? mapping) {
    if (index < 0 || index >= _evaBlocks2bpp.length) {
      return;
    }

    _evaBlocks2bpp[index] = mapping;
  }

  void updateEva4bppMapping(int index, MemoryMapping? mapping) {
    if (index < 0 || index >= _evaBlocks4bpp.length) {
      return;
    }

    _evaBlocks4bpp[index] = mapping;
  }

  @pragma('vm:prefer-inline')
  int readEva2bpp(int eva, int address) {
    final mapping =
        _evaBlocks2bpp[(eva << 3) | ((address >> _ppuBlockAddressWidth) & 0x7)];

    if (mapping == null) {
      return 0;
    }

    return mapping.source[mapping.offset + (address & _ppuBlockMask)];
  }

  @pragma('vm:prefer-inline')
  int readEva4bpp(int eva, int address) {
    final mapping =
        _evaBlocks4bpp[(eva << 4) | ((address >> _ppuBlockAddressWidth) & 0xf)];

    if (mapping == null) {
      return 0;
    }

    return mapping.source[mapping.offset + (address & _ppuBlockMask)];
  }
}

Uint32List _patternSpread(int firstBit) {
  final table = Uint32List(256);

  for (var value = 0; value < 256; value++) {
    var spread = 0;

    for (var lane = 0; lane < 4; lane++) {
      spread |= ((value >> (firstBit + 3 - lane)) & 1) << (8 * lane);
    }

    table[value] = spread;
  }

  return table;
}
