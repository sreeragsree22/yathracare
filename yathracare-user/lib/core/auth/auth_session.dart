import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthSession {
  static final AuthSession instance = AuthSession._internal();
  AuthSession._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  final Map<String, String> _memoryCache = {};
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';
  static const String _mobileKey = 'auth_mobile';
  static const String _nameKey = 'auth_name';
  static const String _dobKey = 'auth_dob';
  static const String _genderKey = 'auth_gender';
  static const String _profilePromptDismissedKey = 'profile_prompt_dismissed';

  bool get _shouldUseStorage {
    try {
      return !Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return true;
    }
  }

  Future<void> saveToken(String token) async {
    _memoryCache[_tokenKey] = token;
    if (_shouldUseStorage) {
      try {
        await _storage.write(key: _tokenKey, value: token);
      } catch (_) {}
    }
  }

  Future<String?> getToken() async {
    if (_shouldUseStorage) {
      try {
        final val = await _storage.read(key: _tokenKey);
        if (val != null && val.isNotEmpty) return val;
      } catch (_) {}
    }
    return _memoryCache[_tokenKey];
  }

  Future<bool> get isAuthenticated async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> saveUser(Map<String, dynamic> userMap) async {
    final str = jsonEncode(userMap);
    _memoryCache[_userKey] = str;
    if (_shouldUseStorage) {
      try {
        await _storage.write(key: _userKey, value: str);
      } catch (_) {}
    }
  }

  Future<Map<String, dynamic>?> getUser() async {
    String? raw;
    if (_shouldUseStorage) {
      try {
        raw = await _storage.read(key: _userKey);
      } catch (_) {}
    }
    raw ??= _memoryCache[_userKey];
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveMobile(String mobile) async {
    _memoryCache[_mobileKey] = mobile;
    if (_shouldUseStorage) {
      try {
        await _storage.write(key: _mobileKey, value: mobile);
      } catch (_) {}
    }
  }

  Future<String?> getMobile() async {
    if (_shouldUseStorage) {
      try {
        final val = await _storage.read(key: _mobileKey);
        if (val != null && val.isNotEmpty) return val;
      } catch (_) {}
    }
    final cached = _memoryCache[_mobileKey];
    if (cached != null && cached.isNotEmpty) return cached;

    // Check user map as well
    final user = await getUser();
    if (user != null && user['mobile'] != null && user['mobile'].toString().isNotEmpty) {
      return user['mobile'].toString();
    }
    return null;
  }

  Future<void> saveName(String name) async {
    _memoryCache[_nameKey] = name;
    if (_shouldUseStorage) {
      try {
        await _storage.write(key: _nameKey, value: name);
      } catch (_) {}
    }
  }

  Future<String?> getName() async {
    if (_shouldUseStorage) {
      try {
        final val = await _storage.read(key: _nameKey);
        if (val != null && val.isNotEmpty) return val;
      } catch (_) {}
    }
    final cached = _memoryCache[_nameKey];
    if (cached != null && cached.isNotEmpty) return cached;
    final user = await getUser();
    if (user != null && user['name'] != null && user['name'].toString().isNotEmpty) {
      return user['name'].toString();
    }
    return null;
  }

  Future<void> saveDob(String dob) async {
    _memoryCache[_dobKey] = dob;
    if (_shouldUseStorage) {
      try {
        await _storage.write(key: _dobKey, value: dob);
      } catch (_) {}
    }
  }

  Future<String?> getDob() async {
    if (_shouldUseStorage) {
      try {
        final val = await _storage.read(key: _dobKey);
        if (val != null && val.isNotEmpty) return val;
      } catch (_) {}
    }
    final cached = _memoryCache[_dobKey];
    if (cached != null && cached.isNotEmpty) return cached;
    final user = await getUser();
    if (user != null && user['dob'] != null && user['dob'].toString().isNotEmpty) {
      return user['dob'].toString();
    }
    return null;
  }

  Future<void> saveGender(String gender) async {
    _memoryCache[_genderKey] = gender;
    if (_shouldUseStorage) {
      try {
        await _storage.write(key: _genderKey, value: gender);
      } catch (_) {}
    }
  }

  Future<String?> getGender() async {
    if (_shouldUseStorage) {
      try {
        final val = await _storage.read(key: _genderKey);
        if (val != null && val.isNotEmpty) return val;
      } catch (_) {}
    }
    final cached = _memoryCache[_genderKey];
    if (cached != null && cached.isNotEmpty) return cached;
    final user = await getUser();
    if (user != null && user['gender'] != null && user['gender'].toString().isNotEmpty) {
      return user['gender'].toString();
    }
    return null;
  }

  Future<bool> isProfilePromptDismissed() async {
    if (_shouldUseStorage) {
      try {
        final val = await _storage.read(key: _profilePromptDismissedKey);
        if (val == 'true') return true;
      } catch (_) {}
    }
    return _memoryCache[_profilePromptDismissedKey] == 'true';
  }

  Future<void> setProfilePromptDismissed(bool dismissed) async {
    _memoryCache[_profilePromptDismissedKey] = dismissed ? 'true' : 'false';
    if (_shouldUseStorage) {
      try {
        await _storage.write(key: _profilePromptDismissedKey, value: dismissed ? 'true' : 'false');
      } catch (_) {}
    }
  }

  Future<void> clearSession() async {
    _memoryCache.clear();
    if (_shouldUseStorage) {
      try {
        await _storage.delete(key: _tokenKey);
        await _storage.delete(key: _userKey);
        await _storage.delete(key: _mobileKey);
        await _storage.delete(key: _nameKey);
        await _storage.delete(key: _dobKey);
        await _storage.delete(key: _genderKey);
        await _storage.delete(key: _profilePromptDismissedKey);
      } catch (_) {}
    }
  }

  Future<void> clearToken() async {
    await clearSession();
  }
}
