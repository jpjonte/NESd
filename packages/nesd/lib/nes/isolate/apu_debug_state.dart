import 'package:flutter/foundation.dart';

@immutable
class const PulseDebugState({
  required final bool enabled,

  /// Duty selector 0-3 (12.5%, 25%, 50%, 75%).
  required final int duty,

  /// Effective volume 0-15: the constant volume or the envelope's
  /// current decay level.
  required final int volume,
  required final int timerPeriod,
});

@immutable
class const TriangleDebugState({
  required final bool enabled,
  required final int timerPeriod,
  required final int linearCounter,
  required final int lengthCounter,
});

@immutable
class const NoiseDebugState({
  required final bool enabled,

  /// Effective volume 0-15.
  required final int volume,

  /// LFSR mode: true = short (93-step), false = long (32767-step).
  required final bool mode,
  required final int timerPeriod,
});

@immutable
class const DmcDebugState({
  required final bool enabled,

  /// Current DAC level 0-127.
  required final int level,
  required final int rate,
  required final int bytesRemaining,
});

@immutable
class const Mmc5DebugState({
  required final PulseDebugState pulse1,
  required final PulseDebugState pulse2,
  required final int pcmLevel,
});

@immutable
class const Namco163ChannelDebugState({
  required final int volume,
  required final int waveLength,
  required final int frequency,
});

@immutable
class const Namco163DebugState({
  required final int enabledChannels,
  required final List<Namco163ChannelDebugState> channels,
});

@immutable
class const Sunsoft5BChannelDebugState({
  required final int volume,
  required final int tonePeriod,
  required final bool usesEnvelope,
  required final bool toneEnabled,
  required final bool noiseEnabled,
});

@immutable
class const Sunsoft5BDebugState({
  required final List<Sunsoft5BChannelDebugState> channels,
});
