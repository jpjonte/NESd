import 'package:file_picker/file_picker.dart';
import 'package:flutter_material_design_icons/flutter_material_design_icons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/nes/debugger/execution_log.dart';
import 'package:nesd/nes/debugger/execution_log_state.dart';
import 'package:nesd/ui/theme/base.dart';

class const ActionBar({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      color: nesdRed[900],
      child: const Row(
        children: [RecordButton(), WriteToFileButton(), ClearButton()],
      ),
    );
  }
}

class const RecordButton({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(executionLogStateProvider);
    final log = ref.read(executionLogProvider);

    return IconButton(
      onPressed: log.toggle,
      icon: Icon(state.enabled ? Icons.stop_circle : MdiIcons.recordCircle),
      color: state.enabled ? nesdRed : Colors.white,
      tooltip: state.enabled ? 'Stop Recording' : 'Start Recording',
    );
  }
}

class const WriteToFileButton({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = ref.watch(executionLogProvider);

    return IconButton(
      onPressed: () async {
        await FilePicker.saveFile(
          bytes: log.dumpAsBytes(),
          fileName: 'nesd.log',
          linuxOptions: const LinuxOptions(saveExtensions: ['log', 'txt']),
          darwinOptions: const DarwinOptions(saveExtensions: ['log', 'txt']),
          windowsOptions: const WindowsOptions(saveExtensions: ['log', 'txt']),
        );
      },
      icon: const Icon(MdiIcons.fileDownload),
      color: Colors.white,
      tooltip: 'Write log to File',
    );
  }
}

class const ClearButton({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = ref.read(executionLogProvider);

    return IconButton(
      onPressed: log.clear,
      icon: const Icon(Icons.delete),
      color: Colors.white,
      tooltip: 'Clear log',
    );
  }
}
