import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/nes/debugger/execution_log.dart';
import 'package:nesd/nes/debugger/execution_log_state.dart';
import 'package:nesd/ui/emulator/debugger/debugger_widget.dart';
import 'package:nesd/ui/emulator/execution_log/action_bar.dart';
import 'package:nesd/ui/emulator/tools/emulator_tool.dart';

class const ExecutionLogWidget({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = ref.watch(executionLogProvider);
    final state = ref.watch(executionLogStateProvider);

    return DefaultTextStyle(
      style: monoStyle,
      child: SizedBox(
        width: executionLogWidth,
        child: Column(
          children: [
            const ActionBar(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: ListView.builder(
                  itemCount: state.lines.length,
                  itemExtent: 20,
                  itemBuilder: (context, index) => ExecutionLogLineWidget(
                    line: log.printLine(state.lines[index]),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const ExecutionLogLineWidget({required final String line, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(height: 20, child: Text(line));
  }
}
