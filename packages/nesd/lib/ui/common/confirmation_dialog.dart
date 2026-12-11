import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class const ConfirmationDialog({
  final Widget? title,
  final Widget? content,
  final Widget? confirmLabel,
  final Widget? cancelLabel,
  super.key,
}) extends ConsumerWidget {
  static Future<bool?> show(
    BuildContext context, {
    Widget? title,
    Widget? content,
    Widget? confirmLabel,
    Widget? cancelLabel,
  }) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: title,
        content: content,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navigator = Navigator.of(context);

    return AlertDialog(
      title: title,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: content,
      ),
      actions: [
        TextButton(
          autofocus: true,
          onPressed: () => navigator.pop(),
          child: cancelLabel ?? const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => navigator.pop(true),
          child: confirmLabel ?? const Text('OK'),
        ),
      ],
    );
  }
}
