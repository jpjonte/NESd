import 'package:nesd/exception/nesd_exception.dart';

class FileNotFound({required String path, super.previous})
    extends NesdException {
  this : super('Could not find $path');
}
