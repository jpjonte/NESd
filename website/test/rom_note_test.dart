import 'package:nesd_website/components/rom_note.dart';
import 'package:test/test.dart';

import 'render.dart';

void main() {
  test('anchors the section so the page can link to it', () async {
    final html = await renderHtml(const RomNote());

    expect(html, contains('id="games"'));
  });
}
