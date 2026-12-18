import 'package:geolocator/geolocator.dart';

/// Ensures only ONE Geolocator permission request is ever in flight across
/// the whole app at a time.
///
/// Root cause this fixes: on a fresh install (permission not yet granted),
/// HomeScreen and MapView each independently called
/// `Geolocator.requestPermission()` at startup. Firing two concurrent
/// permission requests causes the second one to fail/throw on many
/// platform plugin versions ("a request is already in progress"), so
/// whichever caller lost the race never got a resolved permission —
/// leaving the map pin unmoved and the address stuck on "Locating...".
/// Tapping the manual recenter button afterwards worked fine because by
/// then permission was already granted from the earlier (winning) request.
///
/// Usage: everywhere you would have called
/// `Geolocator.checkPermission()` / `Geolocator.requestPermission()`,
/// call `LocationPermissionGate.ensurePermission()` instead. If a request
/// is already running, callers just await the same in-flight future
/// instead of starting a second one.
class LocationPermissionGate {
  static Future<LocationPermission>? _pending;

  static Future<LocationPermission> ensurePermission() {
    final existing = _pending;
    if (existing != null) return existing;

    final future = _request();
    _pending = future;
    future.whenComplete(() => _pending = null);
    return future;
  }

  static Future<LocationPermission> _request() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission;
  }
}
