import 'package:flutter_test/flutter_test.dart';
import 'package:nesd/log/log.dart';
import 'package:nesd/ui/log/log_view_filter.dart';

LogRecord _record({
  required String message,
  LogLevel level = .info,
  LogChannel channel = .app,
  String? error,
}) => LogRecord(
  time: DateTime(2026, 8, 18, 14, 3, 22, 145),
  level: level,
  channel: channel,
  message: message,
  error: error,
);

void main() {
  final everyChannel = LogChannel.values.toSet();

  test('drops records below the minimum level', () {
    final filtered = filterLogRecords(
      [
        _record(message: 'debug', level: .debug),
        _record(message: 'warning', level: .warning),
        _record(message: 'error', level: .error),
      ],
      level: .warning,
      channels: everyChannel,
    );

    expect(
      filtered.map((r) => r.message),
      containsAll(<String>['warning', 'error']),
    );
    expect(filtered.map((r) => r.message), isNot(contains('debug')));
  });

  test('drops records on unselected channels', () {
    final filtered = filterLogRecords(
      [
        _record(message: 'rom', channel: .rom),
        _record(message: 'audio', channel: .audio),
      ],
      level: .debug,
      channels: {.rom},
    );

    expect(filtered.map((r) => r.message), ['rom']);
  });

  test('applies both filters together, not one or the other', () {
    final filtered = filterLogRecords(
      [
        _record(message: 'right channel wrong level', channel: .rom),
        _record(
          message: 'wrong channel right level',
          channel: .audio,
          level: .error,
        ),
        _record(message: 'both right', channel: .rom, level: .error),
      ],
      level: .error,
      channels: {.rom},
    );

    expect(filtered.map((r) => r.message), ['both right']);
  });

  test('returns newest first', () {
    final filtered = filterLogRecords(
      [_record(message: 'older'), _record(message: 'newer')],
      level: .debug,
      channels: everyChannel,
    );

    expect(
      filtered.map((r) => r.message),
      ['newer', 'older'],
      reason:
          'the viewer renders this list into a reverse: true ListView, '
          'so newest-first here is what puts the newest row at the bottom',
    );
  });

  test('search keeps only records whose message contains the text', () {
    final filtered = filterLogRecords(
      [
        _record(message: 'Audio device opened'),
        _record(message: 'frame dropped'),
      ],
      level: .debug,
      channels: everyChannel,
      search: 'AUDIO',
    );

    expect(filtered.map((r) => r.message), [
      'Audio device opened',
    ], reason: 'the match must be case-insensitive');
  });

  test('search also matches against the error text', () {
    final filtered = filterLogRecords(
      [
        _record(message: 'load failed', error: 'FileSystemException: gone'),
        _record(message: 'load succeeded'),
      ],
      level: .debug,
      channels: everyChannel,
      search: 'filesystem',
    );

    expect(filtered.map((r) => r.message), ['load failed']);
  });

  test('records pass when no search is given', () {
    final filtered = filterLogRecords(
      [_record(message: 'anything')],
      level: .debug,
      channels: everyChannel,
    );

    expect(filtered.map((r) => r.message), ['anything']);
  });

  test('selecting no channels yields nothing', () {
    final filtered = filterLogRecords(
      [_record(message: 'rom', channel: .rom)],
      level: .debug,
      channels: const {},
    );

    expect(filtered, isEmpty);
  });
}
