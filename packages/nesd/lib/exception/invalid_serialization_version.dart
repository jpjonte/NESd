import 'package:nesd/exception/nesd_exception.dart';

class InvalidSerializationVersion(String component, int version)
    extends NesdException {
  this
    : super(
        'Invalid serialization version $version'
        ' for $component',
      );
}
