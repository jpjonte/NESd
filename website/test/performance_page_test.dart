import 'package:nesd_website/pages/performance_page.dart';
import 'package:test/test.dart';

import 'render.dart';

void main() {
  late String html;

  setUpAll(() async {
    html = await renderHtml(const PerformancePage(), path: '/performance');
  });

  test('has the heading and the chart container', () {
    expect(html, contains('<h1>Performance</h1>'));
    expect(html, contains('id="perf-chart"'));
    expect(html, contains('class="perf-chart"'));
  });

  test('loads the chart and page scripts', () {
    expect(html, contains('src="/js/perf-chart.js"'));
    expect(html, contains('src="/js/perf-page.js"'));
  });

  test('links the raw data without scripts', () {
    final noscript = html.substring(
      html.indexOf('<noscript>'),
      html.indexOf('</noscript>'),
    );

    expect(
      noscript,
      contains('https://github.com/jpjonte/NESd/tree/perf-data'),
    );
  });
}
