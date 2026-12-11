import 'package:nesd/exception/nesd_exception.dart';

class UnsupportedFileType(String extension) extends NesdException {
  this : super('Unsupported file type: $extension');
}
