import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_icons/jaspr_icons.dart';
import 'package:nesd_website/content.dart';

class const RomNote({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) {
    return section(id: 'games', classes: 'rom-note', [
      div(classes: 'container', [
        const div(classes: 'rom-note-copy', [
          h2([.text('Need some games?')]),
          p([
            .text(
              'People are still making new NES games. These are good places '
              'to start:',
            ),
          ]),
        ]),
        ul(classes: 'rom-sources', [
          for (final source in romSources)
            li([
              a(href: source.url, target: Target.blank, [
                .text(source.label),
                Icon(MaterialIcons.icon_open_in_new, size: 1.rem),
              ]),
            ]),
        ]),
      ]),
    ]);
  }
}
