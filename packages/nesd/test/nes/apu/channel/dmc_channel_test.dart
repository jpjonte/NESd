import 'package:flutter_test/flutter_test.dart';
import 'package:nesd/nes/apu/channel/dmc_channel.dart';

const _fastest = 0x0f;
const _slowest = 0x00;

int _cyclesUntilReload(DMCChannel channel) {
  final bits = channel.bitsRemaining;

  for (var cycles = 1; cycles <= 1000; cycles++) {
    channel.step();

    if (channel.bitsRemaining != bits) {
      return cycles;
    }
  }

  throw StateError('timer never reloaded');
}

int _periodAfterWrite(int delay) {
  final channel = DMCChannel()
    ..reset()
    ..silence = true
    ..writeControl(_fastest);

  _cyclesUntilReload(channel);

  for (var cycle = 0; cycle < delay; cycle++) {
    channel.step();
  }

  channel.writeControl(_slowest);

  return delay + _cyclesUntilReload(channel);
}

void main() {
  group(r'$4010 write around a DMC timer reload', () {
    test('on the reload cycle reloads with the new rate', () {
      expect(_periodAfterWrite(0), dmcTable[_slowest]);
    });

    test('one cycle after the reload still reloads with the new rate', () {
      expect(_periodAfterWrite(1), dmcTable[_slowest]);
    });

    test('two cycles after the reload keeps the old period', () {
      expect(_periodAfterWrite(2), dmcTable[_fastest]);
    });

    test('mid-period only affects the next reload', () {
      final channel = DMCChannel()
        ..reset()
        ..silence = true
        ..writeControl(_fastest);

      _cyclesUntilReload(channel);

      for (var cycle = 0; cycle < 20; cycle++) {
        channel.step();
      }

      channel.writeControl(_slowest);

      expect(20 + _cyclesUntilReload(channel), dmcTable[_fastest]);
      expect(_cyclesUntilReload(channel), dmcTable[_slowest]);
    });
  });
}
