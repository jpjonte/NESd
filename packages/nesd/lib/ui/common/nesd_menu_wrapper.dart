import 'package:material_ui/material_ui.dart';

class const NesdMenuWrapper({required final Widget child})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return Container(
      constraints: BoxConstraints(
        maxWidth: 800,
        maxHeight: mediaQuery.size.height,
      ),
      padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
      child: child,
    );
  }
}
