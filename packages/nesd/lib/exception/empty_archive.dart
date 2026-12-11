import 'package:nesd/exception/nesd_exception.dart';

class EmptyArchive(String path) extends NesdException {
  this : super('Archive $path does not contain a NES ROM.');
}
