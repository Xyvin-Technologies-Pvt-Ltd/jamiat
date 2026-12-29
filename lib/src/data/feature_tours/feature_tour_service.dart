import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jamiat/src/data/services/secure_storage_service.dart';

/// Remembers which first-visit tours were finished or skipped on this device.
class FeatureTourService {
  FeatureTourService._();

  static const _prefix = 'tour_completed_';
  static const _storage = FlutterSecureStorage();

  /// Avoids a repeat while the storage write is still in flight.
  static final Set<String> _completed = {};

  /// True when someone is signed in and has not seen [tourId] yet.
  static Future<bool> shouldShow(String tourId) async {
    if (_completed.contains(tourId)) return false;
    try {
      if (await _storage.read(key: '$_prefix$tourId') == 'true') {
        _completed.add(tourId);
        return false;
      }
      final token = await SecureStorageService().getAuthToken();
      return token != null && token.isNotEmpty;
    } catch (_) {
      // Unreadable storage: stay quiet rather than show the tour every time.
      return false;
    }
  }

  static Future<void> markCompleted(String tourId) async {
    _completed.add(tourId);
    try {
      await _storage.write(key: '$_prefix$tourId', value: 'true');
    } catch (_) {
      // The in-memory flag still covers this session.
    }
  }
}
