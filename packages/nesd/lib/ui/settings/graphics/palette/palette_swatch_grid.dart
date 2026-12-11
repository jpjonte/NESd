import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/common/focus_on_hover.dart';

class const PaletteSwatchGrid({
  required final List<int> colors,
  required final int selected,
  required final ValueChanged<int> onSelected,
  super.key,
}) extends StatelessWidget {
  static Key swatchKey(int index) => ValueKey('paletteSwatch$index');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var row = 0; row < 4; row++)
          Row(
            children: [
              for (var column = 0; column < 16; column++)
                Expanded(
                  child: _Swatch(
                    index: row * 16 + column,
                    colors: colors,
                    selected: selected,
                    highlight: theme.colorScheme.primary,
                    onSelected: onSelected,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class const _Swatch({
  required final int index,
  required final List<int> colors,
  required final int selected,
  required final Color highlight,
  required final ValueChanged<int> onSelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isSelected = index == selected;

    return FocusOnHover(
      child: InkWell(
        key: PaletteSwatchGrid.swatchKey(index),
        onTap: () => onSelected(index),
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: Color(0xff000000 | colors[index]),
              border: Border.all(
                color: isSelected ? highlight : Colors.transparent,
                width: 3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
