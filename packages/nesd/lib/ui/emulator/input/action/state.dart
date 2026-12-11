part of '../input_action.dart';

class const PauseAction({
  required final bool paused,
  required super.title,
  required super.code,
  super.toggleable,
}) extends InputAction;

class const StopAction({required super.title, required super.code})
    extends InputAction;

class const ResetAction({required super.title, required super.code})
    extends InputAction;

class const HardResetAction({required super.title, required super.code})
    extends InputAction;

class const NextFrameAction({required super.title, required super.code})
    extends InputAction;

class const FastForward({required super.title, required super.code})
    extends InputAction {
  this : super(toggleable: true);
}

class const Rewind({required super.title, required super.code})
    extends InputAction {
  this : super(toggleable: true);
}

class const RewindTimelineAction({required super.title, required super.code})
    extends InputAction;

class const DecreaseVolume({required super.title, required super.code})
    extends InputAction;

class const IncreaseVolume({required super.title, required super.code})
    extends InputAction;

const pause = PauseAction(
  paused: true,
  title: 'Pause',
  code: 'state.pause',
  toggleable: true,
);

const unpause = PauseAction(
  paused: false,
  title: 'Unpause',
  code: 'state.unpause',
);

const reset = ResetAction(title: 'Reset', code: 'state.reset');

const hardReset = HardResetAction(title: 'Hard Reset', code: 'state.hardReset');

const nextFrame = NextFrameAction(title: 'Next Frame', code: 'state.nextFrame');

const stop = StopAction(title: 'Stop Game', code: 'state.stop');

const fastForward = FastForward(
  title: 'Fast Forward',
  code: 'state.fastForward',
);

const rewind = Rewind(title: 'Rewind', code: 'state.rewind');

const rewindTimeline = RewindTimelineAction(
  title: 'Rewind Timeline',
  code: 'state.rewindTimeline',
);

const decreaseVolume = DecreaseVolume(
  title: 'Decrease Volume',
  code: 'state.decreaseVolume',
);

const increaseVolume = IncreaseVolume(
  title: 'Increase Volume',
  code: 'state.increaseVolume',
);
