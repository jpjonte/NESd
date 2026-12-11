import 'package:nesd/exception/nesd_exception.dart';

class Stop() extends NesdException {
  this : super('ROM ran into a STP instruction');
}
