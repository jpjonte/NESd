import 'package:nesd/exception/nesd_exception.dart';

class InvalidArchive(String path, {String? reason, super.previous})
    extends NesdException {
  this
    : super(
        reason == null
            ? 'Archive $path could not be read.'
            : 'Archive $path could not be read: $reason',
      );
}
