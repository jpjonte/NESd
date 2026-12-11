import 'package:nesd/exception/nesd_exception.dart';

class FilesystemException({super.previous}) extends NesdException {
  this : super('Filesystem error: $previous');
}
