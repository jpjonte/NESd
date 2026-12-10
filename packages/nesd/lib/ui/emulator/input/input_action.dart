import 'package:collection/collection.dart';
import 'package:nesd/nes/bus.dart';
import 'package:nesd/ui/emulator/input/action/all_actions.dart';
import 'package:nesd/ui/emulator/tools/emulator_tool.dart';

part 'action/controller_press.dart';
part 'action/load_state.dart';
part 'action/save_state.dart';
part 'action/screenshot.dart';
part 'action/state.dart';
part 'action/tools.dart';
part 'action/ui.dart';

sealed class const InputAction({
  required final String title,
  required final String code,
  final bool toggleable = false,
}) {
  static InputAction? fromCode(String? code) {
    if (code == null) {
      return null;
    }

    return allActions.firstWhereOrNull((action) => action.code == code);
  }

  static String? toJson(InputAction? action) => action?.code;

  @override
  String toString() => title;
}
