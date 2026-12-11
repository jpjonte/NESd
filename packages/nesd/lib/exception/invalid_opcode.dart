import 'package:nesd/exception/nesd_exception.dart';
import 'package:nesd/extension/hex_extension.dart';

class InvalidOpcode(int address, int opcode) extends NesdException {
  this
    : super(
        'Invalid opcode ${opcode.toHex()}'
        ' at ${address.toHex(width: 4, prefix: true)}',
      );
}
