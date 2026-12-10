import 'package:nesd/exception/nesd_exception.dart';

class TooManyRoms(String path) extends NesdException {
  this : super('Archive $path contains more than one NES ROM.');
}
