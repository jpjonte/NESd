import 'package:flutter_material_design_icons/flutter_material_design_icons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/nes/debugger/breakpoint.dart';
import 'package:nesd/nes/debugger/debugger.dart';
import 'package:nesd/nes/debugger/debugger_state.dart';
import 'package:nesd/ui/emulator/debugger/address_dialog.dart';
import 'package:nesd/ui/emulator/debugger/breakpoint_dialog.dart';
import 'package:nesd/ui/emulator/debugger/debugger_widget.dart';
import 'package:nesd/ui/emulator/nes_controller.dart';
import 'package:nesd/ui/emulator/tools/emulator_tool.dart';
import 'package:nesd/ui/emulator/tools/emulator_tools_controller.dart';
import 'package:nesd/ui/theme/base.dart';

class const ActionBar({
  required final ScrollController scrollController,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      color: nesdRed[900],
      child: IconTheme(
        data: IconThemeData(color: Theme.of(context).colorScheme.onPrimary),
        child: Row(
          children: [
            const ResumeButton(),
            const PauseButton(),
            const StepIntoButton(),
            const StepOverButton(),
            const StepOutButton(),
            const RunToAddressButton(),
            GoToPcButton(scrollController: scrollController),
            GoToAddressButton(scrollController: scrollController),
            BreakpointListButton(scrollController: scrollController),
            const OpenExecutionLogButton(),
          ],
        ),
      ),
    );
  }
}

class const ResumeButton({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nesController = ref.read(nesControllerProvider);
    final state = ref.watch(debuggerStateProvider);

    return IconButton(
      onPressed: state.enabled ? nesController.unpause : null,
      icon: const Icon(Icons.play_arrow),
      tooltip: 'Resume',
    );
  }
}

class const PauseButton({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nesController = ref.read(nesControllerProvider);
    final state = ref.watch(debuggerStateProvider);

    return IconButton(
      onPressed: !state.enabled ? nesController.pause : null,
      icon: const Icon(Icons.pause),
      tooltip: 'Pause',
    );
  }
}

class const StepIntoButton({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nesController = ref.read(nesControllerProvider);
    final state = ref.watch(debuggerStateProvider);

    return IconButton(
      onPressed: state.enabled ? nesController.stepInto : null,
      icon: const Icon(MdiIcons.debugStepInto),
      tooltip: 'Step Into',
    );
  }
}

class const StepOverButton({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nesController = ref.read(nesControllerProvider);
    final state = ref.watch(debuggerStateProvider);

    return IconButton(
      onPressed: state.enabled ? nesController.stepOver : null,
      icon: const Icon(MdiIcons.debugStepOver),
      tooltip: 'Step Over',
    );
  }
}

class const StepOutButton({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nesController = ref.read(nesControllerProvider);
    final state = ref.watch(debuggerStateProvider);

    return IconButton(
      onPressed: state.enabled && state.canStepOut
          ? nesController.stepOut
          : null,
      icon: const Icon(MdiIcons.debugStepOut),
      tooltip: 'Step Out',
    );
  }
}

class const RunToAddressButton({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debugger = ref.watch(debuggerProvider);
    final nesController = ref.read(nesControllerProvider);

    return IconButton(
      onPressed: () => showDialog(
        context: context,
        builder: (_) => AddressDialog(
          title: 'Run to address',
          onSubmitted: (address) {
            debugger.addBreakpoint(
              Breakpoint(address, hidden: true, removeOnHit: true),
            );

            nesController.unpause();
          },
        ),
      ),
      icon: const Icon(Icons.vertical_align_bottom),
      tooltip: 'Run to address',
    );
  }
}

class const GoToPcButton({
  required final ScrollController scrollController,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debugger = ref.read(debuggerProvider);
    final state = ref.watch(debuggerStateProvider);

    return IconButton(
      onPressed: state.enabled
          ? () {
              final pcOffset = calculateAddressScrollOffset(state, state.PC);

              debugger.selectAddress(state.PC);

              jumpTo(scrollController, pcOffset);
            }
          : null,
      icon: const Icon(Icons.gps_fixed),
      tooltip: 'Go to program counter',
    );
  }
}

class const GoToAddressButton({
  required final ScrollController scrollController,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debugger = ref.read(debuggerProvider);
    final state = ref.watch(debuggerStateProvider);

    return IconButton(
      onPressed: () => showDialog(
        context: context,
        builder: (_) => AddressDialog(
          title: 'Go to address',
          onSubmitted: (address) {
            final offset = calculateAddressScrollOffset(state, address);

            debugger.selectAddress(address);

            jumpTo(scrollController, offset);
          },
        ),
      ),
      icon: const Icon(Icons.subdirectory_arrow_right),
      tooltip: 'Go to address',
    );
  }
}

class const BreakpointListButton({
  required final ScrollController scrollController,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        showDialog(
          context: context,
          builder: (_) => BreakpointDialog(scrollController: scrollController),
        );
      },
      icon: const Icon(Icons.circle),
      tooltip: 'Breakpoints',
    );
  }
}

class const OpenExecutionLogButton({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = ref.watch(
      emulatorToolsControllerProvider.select(
        (tools) => tools.contains(EmulatorTool.executionLog),
      ),
    );
    final tools = ref.read(emulatorToolsControllerProvider.notifier);

    return IconButton(
      onPressed: () => tools.toggle(EmulatorTool.executionLog),
      icon: Icon(open ? Icons.list_alt : Icons.list),
      tooltip: open ? 'Close execution log' : 'Open execution log',
    );
  }
}
