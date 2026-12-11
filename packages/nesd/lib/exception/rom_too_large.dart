import 'package:nesd/exception/nesd_exception.dart';

class RomTooLarge({required Uri url, required int maxBytes})
    extends NesdException {
  this : super('$url is larger than ${maxBytes ~/ (1024 * 1024)} MiB');
}
