// register names don't follow dart naming conventions
// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'execution_log_state.freezed.dart';
part 'execution_log_state.g.dart';

@freezed
sealed class ExecutionLogState with _$ExecutionLogState {
  const factory({
    @Default(false) bool enabled,
    @Default([]) List<ExecutionLogLine> lines,
  }) = _ExecutionLogState;
}

class const ExecutionLogLine({
  required final int address,
  required final int opcode,
  required final List<int> operands,
  required final String instruction,
  required final String disassembly,
  required final int? effectiveAddress,
  required final int? value,
  required final int A,
  required final int X,
  required final int Y,
  required final int SP,
  required final int P,
  required final int scanline,
  required final int cycle,
});

@riverpod
class ExecutionLogStateNotifier extends _$ExecutionLogStateNotifier {
  @override
  ExecutionLogState build() {
    return const ExecutionLogState();
  }

  ExecutionLogState get executionLogState => state;

  set executionLogState(ExecutionLogState state) {
    this.state = state;
  }

  void enable() {
    executionLogState = executionLogState.copyWith(enabled: true);
  }

  void disable() {
    executionLogState = executionLogState.copyWith(enabled: false);
  }

  void toggle() {
    executionLogState = executionLogState.copyWith(
      enabled: !executionLogState.enabled,
    );
  }

  void setLines(List<ExecutionLogLine> lines) {
    executionLogState = executionLogState.copyWith(lines: lines);
  }

  void clear() {
    executionLogState = executionLogState.copyWith(lines: []);
  }
}
