import 'package:nesd/exception/nesd_exception.dart';

class UnsupportedMapper(int mapperId, int subMapperId) extends NesdException {
  this : super('Unsupported mapper: $mapperId (submapper $subMapperId)');
}
