import 'dart:convert';

import 'benchmark_point.dart';

class AxisCommit {
  const AxisCommit({
    required this.sha,
    required this.subject,
    required this.time,
  });

  final String sha;
  final String subject;
  final DateTime time;
}

final _versionTag = RegExp(r'^\d+\.\d+\.\d+$');

const dataPlaceholder = '/*__DATA__*/';

const scriptPlaceholder = '/*__CHART_JS__*/';

Map<String, Object?> buildChartData({
  required List<BenchmarkPoint> points,
  required List<AxisCommit> axis,
  required Map<String, String> tagsBySha,
}) {
  final indexBySha = {for (final (i, c) in axis.indexed) c.sha: i};
  final series = <String, _Series>{};
  var offAxis = 0;

  for (final point in points) {
    final i = indexBySha[point.commit];

    if (i == null) {
      offAxis++;

      continue;
    }

    final params = _sortedParams(point.params);

    series
        .putIfAbsent(jsonEncode(params), () => _Series(params))
        .add(i, point.values);
  }

  final releases = [
    for (final MapEntry(key: sha, value: tag) in tagsBySha.entries)
      if (_versionTag.hasMatch(tag) && indexBySha[sha] != null)
        {'i': indexBySha[sha], 'tag': tag},
  ]..sort((a, b) => (a['i']! as int).compareTo(b['i']! as int));

  return {
    'commits': [
      for (final c in axis)
        {
          'sha': c.sha,
          'subject': c.subject,
          'time': c.time.toUtc().toIso8601String(),
        },
    ],
    'releases': releases,
    'series': [for (final s in series.values) s.toJson()],
    'offAxis': offAxis,
  };
}

Map<String, String> _sortedParams(Map<String, String> params) => {
  for (final key in params.keys.toList()..sort()) key: params[key]!,
};

class _Series {
  _Series(this.params);

  final Map<String, String> params;
  final _byIndex = <int, Map<String, List<num>>>{};

  void add(int i, Map<String, num> values) {
    final point = _byIndex.putIfAbsent(i, () => {});

    for (final MapEntry(:key, :value) in values.entries) {
      point.putIfAbsent(key, () => []).add(value);
    }
  }

  Map<String, Object?> toJson() {
    final indices = _byIndex.keys.toList()..sort();

    return {
      'params': params,
      'points': [
        for (final i in indices) {'i': i, ..._byIndex[i]!},
      ],
    };
  }
}

List<AxisCommit> parseAxis(String log) => [
  for (final line in const LineSplitter().convert(log))
    if (line.isNotEmpty) _axisCommit(line),
];

AxisCommit _axisCommit(String line) {
  final first = line.indexOf('\t');
  final second = line.indexOf('\t', first + 1);

  return AxisCommit(
    sha: line.substring(0, first),
    time: DateTime.parse(line.substring(first + 1, second)).toUtc(),
    subject: line.substring(second + 1),
  );
}

Map<String, String> parseTags(String refs) {
  final tags = <String, String>{};

  for (final line in const LineSplitter().convert(refs)) {
    final fields = line.trim().split(' ');

    if (fields.length < 2) {
      continue;
    }

    final tag = fields[0];
    final sha = fields.length > 2 && fields[2].isNotEmpty
        ? fields[2]
        : fields[1];

    if (!tags.containsKey(sha) || _versionTag.hasMatch(tag)) {
      tags[sha] = tag;
    }
  }

  return tags;
}

final _remoteUrl = RegExp(
  r'^(?:https?://|ssh://)?(?:[^@/]+@)?([^/:]+)[:/](?:\d+/)?(.+?)(?:\.git)?/?$',
);

final _hostName = RegExp(r'^[a-z0-9-]+(\.[a-z0-9-]+)+$', caseSensitive: false);

String? commitUrlBase(String remote) {
  final match = _remoteUrl.firstMatch(remote.trim());

  if (match == null || !_hostName.hasMatch(match.group(1)!)) {
    return null;
  }

  return 'https://${match.group(1)}/${match.group(2)}/commit/';
}

List<BenchmarkPoint> parsePoints(String jsonl) => [
  for (final line in const LineSplitter().convert(jsonl))
    if (line.trim().isNotEmpty)
      BenchmarkPoint.fromJson(jsonDecode(line) as Map<String, dynamic>),
];

String embedChartData(String template, Map<String, Object?> data) {
  final json = jsonEncode(data)
      .replaceAll('</', r'<\/')
      .replaceAll('<!--', r'\u003c!--');

  return template.replaceFirst(dataPlaceholder, json);
}

String embedChartScript(String template, String script) {
  if (!template.contains(scriptPlaceholder)) {
    throw StateError('Template has no $scriptPlaceholder placeholder');
  }

  return template.replaceFirst(scriptPlaceholder, script);
}
