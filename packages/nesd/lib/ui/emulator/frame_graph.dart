import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/emulator/frame_graph_history.dart';
import 'package:nesd/ui/emulator/frame_graph_painter.dart';

class const FrameGraph({required final FrameGraphHistory history, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: SizedBox(
        width: double.infinity,
        height: frameGraphHeight,
        child: CustomPaint(painter: FrameGraphPainter(history: history)),
      ),
    );
  }
}
