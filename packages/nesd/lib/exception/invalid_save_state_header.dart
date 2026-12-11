import 'package:nesd/exception/nesd_exception.dart';

class InvalidSaveStateHeader(List<int> header) extends NesdException {
  this
    : super(
        'Invalid Save State: Expected "NESd" as header,'
        ' got ${header[0]}${header[1]}${header[2]}${header[3]}',
      );
}
