import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/outline_text.dart';
import 'package:nesd/ui/theme/base.dart';
import 'package:nesd/ui/toast/toaster.dart';

class const ToastOverlay({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toasts = ref.watch(toastStateProvider);

    return Align(
      alignment: Alignment.bottomCenter,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: toasts.length.toDouble()),
        duration: const Duration(milliseconds: 100),
        builder: (context, offset, child) => Transform.translate(
          offset: Offset(0, 32 * (toasts.length.toDouble() - offset)),
          child: child,
        ),
        child: Column(
          mainAxisSize: .min,
          children: [
            for (final toast in toasts)
              ToastWidget(toast, isFirst: toast == toasts.first),
          ],
        ),
      ),
    );
  }
}

class const ToastWidget(
  final Toast toast, {
  required final bool isFirst,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeData = Theme.of(context);
    final textStyle = themeData.textTheme.bodyLarge!.copyWith(
      fontSize: 18,
      fontVariations: const [.weight(700)],
    );

    final color = switch (toast.type) {
      .info => Colors.blue[800]!,
      .warning => Colors.orange[800]!,
      .error => nesdRed[600]!,
    };

    final outlineColor = switch (toast.type) {
      .info => Colors.blue[100]!,
      .warning => Colors.orange[100]!,
      .error => nesdRed[200]!,
    };

    return MouseRegion(
      cursor: WidgetStateMouseCursor.clickable,
      child: GestureDetector(
        onTap: () => ref.read(toasterProvider).dismiss(toast),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: StrokeText(
            toast.message,
            strokeColor: outlineColor,
            style: textStyle.copyWith(color: color),
          ),
        ),
      ),
    );
  }
}
