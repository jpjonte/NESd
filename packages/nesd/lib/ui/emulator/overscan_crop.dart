import 'package:flutter/widgets.dart';
import 'package:nesd/ui/emulator/overscan.dart';

class const OverscanCrop({
  required final Overscan overscan,
  required final int imageWidth,
  required final int imageHeight,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (overscan == Overscan.none) {
      return child;
    }

    return ClipRect(
      child: LayoutBuilder(
        builder: (_, constraints) {
          final scaleX =
              constraints.maxWidth / overscan.visibleWidth(imageWidth);
          final scaleY =
              constraints.maxHeight / overscan.visibleHeight(imageHeight);

          return Stack(
            alignment: Alignment.topLeft,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -overscan.left * scaleX,
                top: -overscan.top * scaleY,
                width: imageWidth * scaleX,
                height: imageHeight * scaleY,
                child: child,
              ),
            ],
          );
        },
      ),
    );
  }
}
