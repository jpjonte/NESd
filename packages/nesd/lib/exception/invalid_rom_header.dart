import 'dart:typed_data';

import 'package:nesd/exception/nesd_exception.dart';

class InvalidRomHeader(Uint8List header) extends NesdException {
  this
    : super(
        'Invalid ROM: Expected "NES" at 0x00-0x03,'
        ' got ${header[0]}${header[1]}${header[2]}',
      );
}
