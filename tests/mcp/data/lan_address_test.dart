import 'dart:io';

import 'package:cyclescope/mcp/data/lan_address.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  LanInterface nic(String name, List<String> ips) =>
      (name: name, addresses: [for (final ip in ips) InternetAddress(ip)]);

  test('prefers the Wi-Fi address', () {
    expect(
      pickLanAddress([
        nic('tun0', ['100.64.1.2']),
        nic('wlan0', ['192.168.178.23']),
      ]),
      '192.168.178.23',
    );
  });

  test('falls back to a private, then any other address', () {
    expect(
      pickLanAddress([
        nic('rmnet0', ['100.64.1.2']),
        nic('x', ['10.0.0.5']),
      ]),
      '10.0.0.5',
    );
    expect(
      pickLanAddress([
        nic('rmnet0', ['100.64.1.2']),
      ]),
      '100.64.1.2',
    );
  });

  test('never loopback or link-local; null without an address', () {
    expect(
      pickLanAddress([
        nic('lo', ['127.0.0.1']),
        nic('wlan0', ['169.254.3.4']),
      ]),
      isNull,
    );
  });
}
