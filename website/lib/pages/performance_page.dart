import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:nesd_website/components/page_shell.dart';

const _perfDataUrl = 'https://github.com/jpjonte/NESd/tree/perf-data';

class const PerformancePage() extends StatelessComponent {
  @override
  Component build(BuildContext context) {
    return const PageShell(
      path: '/performance',
      children: [
        div(classes: 'perf-page container', [
          h1([.text('Performance')]),
          p(classes: 'perf-intro', [
            .text(
              'How fast NESd runs on a fixed benchmark machine, commit by '
              'commit since mid-2024.',
            ),
          ]),
          div(id: 'perf-chart', classes: 'perf-chart', [
            Component.element(
              tag: 'noscript',
              children: [
                .text('The chart needs JavaScript. The raw results are on '),
                a(href: _perfDataUrl, [.text('GitHub')]),
                .text('.'),
              ],
            ),
          ]),
          script(src: '/js/perf-chart.js', defer: true),
          script(src: '/js/perf-page.js', defer: true),
        ]),
      ],
    );
  }
}
