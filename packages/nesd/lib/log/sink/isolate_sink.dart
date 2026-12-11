import 'package:nesd/log/log_record.dart';
import 'package:nesd/log/log_sink.dart';
import 'package:nesd/nes/isolate/nes_isolate_event.dart';

class const IsolateSink({
  required final void Function(NesIsolateEvent event) send,
}) extends LogSink {
  @override
  void add(LogRecord record) => send(LogEvent(record: record));
}
