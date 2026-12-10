import 'dart:io';

/// Name and addresses of one network interface.
typedef LanInterface = ({String name, List<InternetAddress> addresses});

/// The IPv4 address other devices in the same network reach the phone at:
/// the Wi-Fi or Ethernet interface first, then a private address of any
/// interface, then any other usable IPv4 address (e.g. a VPN such as
/// Tailscale). Null when there is none.
String? pickLanAddress(List<LanInterface> interfaces) {
  final usable = [
    for (final nic in interfaces)
      for (final a in nic.addresses)
        if (a.type == InternetAddressType.IPv4 &&
            !a.isLoopback &&
            !a.isLinkLocal)
          (name: nic.name, address: a.address),
  ];
  bool isLocalNic(String name) =>
      name.startsWith('wlan') ||
      name.startsWith('eth') ||
      name.startsWith('en');
  bool isPrivate(String ip) =>
      ip.startsWith('10.') ||
      ip.startsWith('192.168.') ||
      RegExp(r'^172\.(1[6-9]|2\d|3[01])\.').hasMatch(ip);

  for (final candidate in [
    ...usable.where((u) => isLocalNic(u.name)),
    ...usable.where((u) => isPrivate(u.address)),
    ...usable,
  ]) {
    return candidate.address;
  }
  return null;
}

/// [pickLanAddress] over the interfaces of this device.
Future<String?> findLanAddress() async {
  try {
    final list = await NetworkInterface.list(type: InternetAddressType.IPv4);
    return pickLanAddress([
      for (final nic in list) (name: nic.name, addresses: nic.addresses),
    ]);
  } on SocketException {
    return null;
  }
}
