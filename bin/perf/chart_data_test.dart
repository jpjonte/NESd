import 'package:flutter_test/flutter_test.dart';

import 'benchmark_point.dart';
import 'chart_data.dart';

final _c1 = '1' * 40;
final _c2 = '2' * 40;
final _cx = 'f' * 40;

final _axis = [
  AxisCommit(sha: _c1, subject: 'First', time: DateTime.utc(2026, 11, 1)),
  AxisCommit(sha: _c2, subject: 'Second', time: DateTime.utc(2026, 11, 2)),
];

BenchmarkPoint _point(
  String commit, {
  String machine = 'mbp',
  num median = 10,
  String rom = 'mmc3_smb3',
}) => BenchmarkPoint(
  commit: commit,
  commitTime: DateTime.utc(2026, 11),
  ts: DateTime.utc(2026, 11, 15),
  params: {'bench': 'suite', 'machine': machine, 'rom': rom},
  values: {
    'frame_us_median': median,
    'frame_us_p90': median + 1,
    'fps_flatout': 1000,
  },
);

Map<String, Object?> _build(
  List<BenchmarkPoint> points, {
  Map<String, String> tagsBySha = const {},
}) => buildChartData(points: points, axis: _axis, tagsBySha: tagsBySha);

List<Map<String, Object?>> _series(Map<String, Object?> data) =>
    (data['series']! as List).cast<Map<String, Object?>>();

List<Map<String, Object?>> _points(Map<String, Object?> series) =>
    (series['points']! as List).cast<Map<String, Object?>>();

void main() {
  test('drops points off the axis', () {
    final series = _series(_build([_point(_c2), _point(_cx)]));

    expect(series, hasLength(1));
    expect(_points(series.single).single['i'], 1);
  });

  test('counts the points dropped off the axis', () {
    expect(_build([_point(_c2), _point(_cx), _point(_cx)])['offAxis'], 2);
    expect(_build([_point(_c1)])['offAxis'], 0);
  });

  test('groups launches of one commit and splits series by params', () {
    final series = _series(
      _build([
        _point(_c1, median: 10),
        _point(_c1, median: 11),
        _point(_c1, median: 12),
        _point(_c1, machine: 'SM-T720', median: 30),
      ]),
    );

    expect(series, hasLength(2));

    final mac = series.singleWhere(
      (s) => (s['params']! as Map)['machine'] == 'mbp',
    );
    final point = _points(mac).single;

    expect(point['i'], 0);
    expect(point['frame_us_median'], [10, 11, 12]);
    expect(point['frame_us_p90'], [11, 12, 13]);
    expect(point['fps_flatout'], [1000, 1000, 1000]);
  });

  test('series points are sorted by axis index', () {
    final series = _series(_build([_point(_c2), _point(_c1)]));

    expect(_points(series.single).map((p) => p['i']), [0, 1]);
  });

  test('only version tags become releases', () {
    final data = _build(
      [],
      tagsBySha: {_c1: '0.21.3', _c2: 'nightly', _cx: '0.21.2'},
    );

    expect(data['releases'], [
      {'i': 0, 'tag': '0.21.3'},
    ]);
  });

  test('commits carry subject and time in axis order', () {
    expect(_build([])['commits'], [
      {'sha': _c1, 'subject': 'First', 'time': '2026-11-01T00:00:00.000Z'},
      {'sha': _c2, 'subject': 'Second', 'time': '2026-11-02T00:00:00.000Z'},
    ]);
  });

  test('parses first-parent log lines with tabs in the subject', () {
    final axis = parseAxis(
      '$_c1\t2026-11-01T10:00:00+01:00\tFirst\n'
      '$_c2\t2026-11-02T00:00:00Z\tTab\tin subject\n',
    );

    expect(axis.map((c) => c.sha), [_c1, _c2]);
    expect(axis.first.time, DateTime.utc(2026, 11, 1, 9));
    expect(axis.last.subject, 'Tab\tin subject');
  });

  test('tags resolve to the peeled commit when annotated', () {
    final tags = parseTags(
      '0.21.2 $_cx $_c1\n'
      '0.21.3 $_c2 \n',
    );

    expect(tags, {_c1: '0.21.2', _c2: '0.21.3'});
  });

  test('embedded data cannot close the script element', () {
    final html = embedChartData('<script>const d = /*__DATA__*/;</script>', {
      'subject': '</script><b>x</b>',
    });

    expect(html, isNot(contains('</script><b>')));
    expect(html, contains(r'<\/script><b>x<\/b>'));
    expect(html, endsWith(';</script>'));
  });

  test('embedChartScript replaces the script placeholder once', () {
    expect(
      embedChartScript('<script>/*__CHART_JS__*/</script>', 'x()'),
      '<script>x()</script>',
    );
    expect(
      () => embedChartScript('<script></script>', 'x()'),
      throwsStateError,
    );
  });

  test('parses JSONL rows and skips blank lines', () {
    final points = parsePoints(
      '\n${_point(_c1).toJson()}\n\n${_point(_c2).toJson()}\n',
    );

    expect(points.map((p) => p.commit), [_c1, _c2]);
  });

  group('commitUrlBase', () {
    test('handles SSH, HTTPS and ssh:// remotes', () {
      for (final remote in [
        'git@github.com:someone/nesd.git',
        'https://github.com/someone/nesd.git',
        'https://github.com/someone/nesd',
        'ssh://git@github.com/someone/nesd.git',
      ]) {
        expect(
          commitUrlBase(remote),
          'https://github.com/someone/nesd/commit/',
          reason: remote,
        );
      }
    });

    test('returns null for local paths', () {
      expect(commitUrlBase('/srv/git/nesd.git'), isNull);
      expect(commitUrlBase('../nesd'), isNull);
    });
  });
}
