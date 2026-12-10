import 'package:material_ui/material_ui.dart';

class const NesdAppBar({
  final Widget? title,
  final List<Widget>? actions,
  super.key,
}) extends StatelessWidget implements PreferredSizeWidget {
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final canDismiss = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;

    return AppBar(
      leading: canDismiss
          ? FocusTraversalGroup(
              descendantsAreTraversable: false,
              child: const BackButton(),
            )
          : null,
      title: title,
      actions: actions,
    );
  }
}
