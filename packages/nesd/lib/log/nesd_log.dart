import 'package:nesd/log/log_channel.dart';
import 'package:nesd/log/log_level.dart';
import 'package:nesd/log/log_record.dart';
import 'package:nesd/log/log_sink.dart';

class NesdLog({
  List<LogSink> sinks = const [],
  var LogLevel minimumLevel = LogLevel.info,
  final String? isolate,
}) {
  static NesdLog instance = NesdLog();

  // ignore: use_setters_to_change_properties
  static void install(NesdLog log) => instance = log;

  final List<LogSink> _sinks = [...sinks];

  late final ChannelLog app = ChannelLog(this, .app);
  late final ChannelLog rom = ChannelLog(this, .rom);
  late final ChannelLog emulator = ChannelLog(this, .emulator);
  late final ChannelLog audio = ChannelLog(this, .audio);
  late final ChannelLog video = ChannelLog(this, .video);
  late final ChannelLog input = ChannelLog(this, .input);
  late final ChannelLog settings = ChannelLog(this, .settings);
  late final ChannelLog storage = ChannelLog(this, .storage);
  late final TelemetryLog telemetry = TelemetryLog(this);

  T? sinkOfType<T extends LogSink>() {
    for (final sink in _sinks) {
      if (sink is T) {
        return sink;
      }
    }

    return null;
  }

  void addSink(LogSink sink, {Iterable<LogRecord> replay = const []}) {
    for (final record in replay) {
      sink.add(record);
    }

    _sinks.add(sink);
  }

  void add(LogRecord record) {
    for (final sink in _sinks) {
      try {
        sink.add(record);
      } on Object {
        // ignore exceptions so logging doesn't break anything
      }
    }
  }

  void ingest(LogRecord record) {
    for (final sink in _sinks) {
      if (sink.emitsAtOriginOnly) {
        continue;
      }

      try {
        sink.add(record);
      } on Object {
        // ignore exceptions so logging doesn't break anything
      }
    }
  }

  Future<void> close() async {
    for (final sink in _sinks) {
      await sink.close();
    }
  }
}

class const ChannelLog(final NesdLog _log, final LogChannel channel) {
  void debug(
    String message, {
    Map<String, Object?>? context,
    Object? error,
    StackTrace? stackTrace,
  }) => _write(.debug, message, context, error, stackTrace);

  void info(
    String message, {
    Map<String, Object?>? context,
    Object? error,
    StackTrace? stackTrace,
  }) => _write(.info, message, context, error, stackTrace);

  void warning(
    String message, {
    Map<String, Object?>? context,
    Object? error,
    StackTrace? stackTrace,
  }) => _write(.warning, message, context, error, stackTrace);

  void error(
    String message, {
    Map<String, Object?>? context,
    Object? error,
    StackTrace? stackTrace,
  }) => _write(.error, message, context, error, stackTrace);

  void _write(
    LogLevel level,
    String message,
    Map<String, Object?>? context,
    Object? error,
    StackTrace? stackTrace,
  ) {
    if (level.index < _log.minimumLevel.index) {
      return;
    }

    _log.add(
      LogRecord(
        time: .now(),
        level: level,
        channel: channel,
        message: message,
        context: context,
        error: error?.toString(),
        stackTrace: stackTrace?.toString(),
        isolate: _log.isolate,
      ),
    );
  }
}

class const TelemetryLog(final NesdLog _log) {
  void emit(String line) => _log.add(
    LogRecord(
      time: .now(),
      level: .debug,
      channel: .telemetry,
      message: line,
      isolate: _log.isolate,
    ),
  );
}
