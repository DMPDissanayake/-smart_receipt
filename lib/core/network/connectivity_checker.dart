import 'dart:async';
import 'dart:io';

/// Whether the device can reach the internet.
abstract interface class ConnectivityChecker {
  Future<bool> get hasConnection;
}

/// Looks up a host name. Injected so tests don't use the network.
typedef HostLookup = Future<List<InternetAddress>> Function(String host);

/// Checks connectivity with a DNS lookup of [host]; no extra dependency.
class DnsConnectivityChecker implements ConnectivityChecker {
  /// The AI API's host, so the check matches the service the app calls.
  static const String defaultHost = 'generativelanguage.googleapis.com';

  final String host;
  final Duration timeout;
  final HostLookup _lookup;

  DnsConnectivityChecker({
    this.host = defaultHost,
    this.timeout = const Duration(seconds: 5),
    HostLookup? lookup,
  }) : _lookup = lookup ?? InternetAddress.lookup;

  @override
  Future<bool> get hasConnection async {
    try {
      final addresses = await _lookup(host).timeout(timeout);
      return addresses.isNotEmpty;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    }
  }
}
