import 'dart:convert';

class BenchmarkPoint {
  const BenchmarkPoint({
    required this.commit,
    required this.commitTime,
    required this.ts,
    required this.params,
    required this.values,
  });

  factory BenchmarkPoint.fromJson(Map<String, dynamic> json) => BenchmarkPoint(
    commit: json['commit'] as String,
    commitTime: DateTime.parse(json['commit_time'] as String).toUtc(),
    ts: DateTime.parse(json['ts'] as String).toUtc(),
    params: Map<String, String>.from(json['params'] as Map),
    values: Map<String, num>.from(json['values'] as Map),
  );

  factory BenchmarkPoint.fromBenchmarkLine(
    BenchmarkLine line, {
    required String commit,
    required DateTime commitTime,
    required DateTime ts,
    required Map<String, String> params,
  }) => BenchmarkPoint(
    commit: commit,
    commitTime: commitTime,
    ts: ts,
    params: {...params, 'rom': line.label},
    values: {
      'frame_us_median': line.medianUs,
      'frame_us_p90': line.p90Us,
      'fps_flatout': line.flatoutFps,
    },
  );

  final String commit;
  final DateTime commitTime;
  final DateTime ts;
  final Map<String, String> params;
  final Map<String, num> values;

  Map<String, Object> toMap() => {
    'commit': commit,
    'commit_time': commitTime.toUtc().toIso8601String(),
    'ts': ts.toUtc().toIso8601String(),
    'params': _sorted(params),
    'values': _sorted(values),
  };

  String toJson() => jsonEncode(toMap());
}

Map<String, V> _sorted<V>(Map<String, V> map) => {
  for (final key in map.keys.toList()..sort()) key: map[key] as V,
};

class BenchmarkLine {
  const BenchmarkLine({
    required this.label,
    required this.rom,
    required this.frames,
    required this.medianUs,
    required this.p90Us,
    required this.flatoutFps,
  });

  final String label;
  final String rom;
  final int frames;
  final int medianUs;
  final int p90Us;
  final double flatoutFps;
}

const _benchMarker = 'NESD_BENCH ';
const _doneMarker = 'NESD_BENCH_DONE';

({List<BenchmarkLine> lines, bool done}) parseBenchmarkOutput(
  Iterable<String> lines,
) {
  final parsed = <BenchmarkLine>[];
  var done = false;

  for (final raw in lines) {
    final line = raw.replaceAll('\r', '');

    if (line.contains(_doneMarker)) {
      done = true;

      continue;
    }

    final parsedLine = _parseBenchmarkLine(line);

    if (parsedLine != null) {
      parsed.add(parsedLine);
    }
  }

  return (lines: parsed, done: done);
}

BenchmarkLine? _parseBenchmarkLine(String line) {
  final start = line.indexOf(_benchMarker);

  if (start < 0) {
    return null;
  }

  final fields = <String, String>{};

  for (final token in line.substring(start + _benchMarker.length).split(' ')) {
    final eq = token.indexOf('=');

    if (eq > 0) {
      fields[token.substring(0, eq)] = token.substring(eq + 1).trim();
    }
  }

  final label = fields['label'];
  final rom = fields['rom'];
  final frames = int.tryParse(fields['frames'] ?? '');
  final median = int.tryParse(fields['median_us'] ?? '');
  final p90 = int.tryParse(fields['p90_us'] ?? '');
  final fps = double.tryParse(fields['flatout_fps'] ?? '');

  if (label == null ||
      rom == null ||
      frames == null ||
      median == null ||
      p90 == null ||
      fps == null) {
    return null;
  }

  return BenchmarkLine(
    label: label,
    rom: rom,
    frames: frames,
    medianUs: median,
    p90Us: p90,
    flatoutFps: fps,
  );
}
