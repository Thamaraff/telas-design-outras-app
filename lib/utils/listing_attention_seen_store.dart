import 'package:shared_preferences/shared_preferences.dart';

class ListingAttentionSeenStore {
  static final Map<String, String> _memory = <String, String>{};
  static bool _primed = false;

  static Future<void> prime() async {
    if (_primed) return;
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs
        .getKeys()
        .where((key) => key.startsWith('listing_attention_seen::'));
    for (final key in keys) {
      final value = prefs.getString(key);
      if (value != null) {
        _memory[key] = value;
      }
    }
    _primed = true;
  }

  static Future<void> markSeen({
    required String userId,
    required String targetPath,
    required String kind,
    required String signature,
  }) async {
    if (userId.isEmpty || targetPath.isEmpty || signature.isEmpty) return;
    final storageKey = _key(userId, targetPath, kind);
    _memory[storageKey] = signature;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, signature);
  }

  static Future<bool> isSeen({
    required String userId,
    required String targetPath,
    required String kind,
    required String signature,
  }) async {
    if (userId.isEmpty || targetPath.isEmpty || signature.isEmpty) {
      return false;
    }
    final storageKey = _key(userId, targetPath, kind);
    final cached = _memory[storageKey];
    if (cached != null) {
      return cached == signature;
    }
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(storageKey);
    if (stored != null) {
      _memory[storageKey] = stored;
    }
    return stored == signature;
  }

  static bool isSeenSync({
    required String userId,
    required String targetPath,
    required String kind,
    required String signature,
  }) {
    if (userId.isEmpty || targetPath.isEmpty || signature.isEmpty) {
      return false;
    }
    return _memory[_key(userId, targetPath, kind)] == signature;
  }

  static String _key(String userId, String targetPath, String kind) =>
      'listing_attention_seen::$userId::$targetPath::$kind';
}
