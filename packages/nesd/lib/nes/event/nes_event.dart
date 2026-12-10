import 'dart:typed_data';

import 'package:nesd/nes/cpu/operation.dart';

sealed class const NesEvent();

class const FrameNesEvent({
  required final Float32List samples,
  required final Duration frameTime,
  required final int frame,
  required final Duration sleepTime,
  required final int rewindSize,
  final bool stepped = false,
}) extends NesEvent;

class DebuggerNesEvent extends NesEvent;

class SuspendNesEvent extends NesEvent;

class ResumeNesEvent extends NesEvent;

class const StepNesEvent(final int opcode, final Operation operation)
    extends NesEvent;

class const ErrorNesEvent(final Object error) extends NesEvent;
