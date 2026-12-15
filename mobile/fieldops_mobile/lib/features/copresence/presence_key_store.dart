import 'dart:convert';

import '../../core/api/session_store.dart';

/// The key behind this person's rolling code, kept in the phone's keystore so the
/// code still shows without internet. Belongs to one person; removed at sign-out.
class PresenceKey {
  final String key;
  final int periodSeconds;
  final int digits;
  const PresenceKey({required this.key, required this.periodSeconds, required this.digits});
}

class PresenceKeyStore {
  static const _name = 'presence_key_v1';

  final SecureKeyValue _storage;
  PresenceKeyStore([SecureKeyValue? storage]) : _storage = storage ?? FlutterSecureKeyValue();

  /// Null when nothing is saved, it belongs to someone else, or it cannot be read.
  Future<PresenceKey?> read(String staffId) async {
    try {
      final raw = await _storage.read(_name);
      if (raw == null) return null;
      final m = jsonDecode(raw) as Map<String, dynamic>;
      if (m['staffId'] != staffId) return null;
      return PresenceKey(
        key: m['key'] as String,
        periodSeconds: m['periodSeconds'] as int,
        digits: m['digits'] as int,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> save(String staffId, PresenceKey k) => _storage.write(
        _name,
        jsonEncode({'staffId': staffId, 'key': k.key, 'periodSeconds': k.periodSeconds, 'digits': k.digits}),
      );

  Future<void> clear() => _storage.delete(_name);
}
