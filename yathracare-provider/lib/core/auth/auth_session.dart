import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:yathracare_provider/features/auth/data/models/user_model.dart';

class AuthSession {
  AuthSession._();
  static final AuthSession instance = AuthSession._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String _tokenKey = 'provider_auth_token';
  static const String _tokenTypeKey = 'provider_token_type';
  static const String _providerKey = 'provider_auth_data';

  String? _token;
  String? _tokenType;
  ProviderDataModel? _provider;

  String? get token => _token;
  String? get tokenType => _tokenType;
  ProviderDataModel? get provider => _provider;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  Future<void> init() async {
    try {
      _token = await _storage.read(key: _tokenKey);
      _tokenType = await _storage.read(key: _tokenTypeKey) ?? 'Bearer';
      final providerStr = await _storage.read(key: _providerKey);
      if (providerStr != null && providerStr.isNotEmpty) {
        final decoded = jsonDecode(providerStr);
        if (decoded is Map<String, dynamic>) {
          _provider = ProviderDataModel.fromJson(decoded);
        }
      }
      debugPrint(
          '🔑 [AuthSession] Initialized. Logged in: $isAuthenticated (Provider ID: ${_provider?.id})');
    } catch (e) {
      debugPrint('⚠️ [AuthSession] Failed to initialize session: $e');
      _token = null;
      _tokenType = null;
      _provider = null;
    }
  }

  Future<void> setToken(String token, {String tokenType = 'Bearer'}) async {
    _token = token;
    _tokenType = tokenType;
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _tokenTypeKey, value: tokenType);
  }

  Future<void> saveAuthData({
    required String token,
    String? tokenType,
    ProviderDataModel? provider,
  }) async {
    _token = token;
    _tokenType = tokenType ?? 'Bearer';
    _provider = provider;
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _tokenTypeKey, value: _tokenType);
    if (provider != null) {
      await _storage.write(
          key: _providerKey, value: jsonEncode(provider.toJson()));
    }
    debugPrint(
        '💾 [AuthSession] Saved provider session (ID: ${provider?.id}, Mobile: ${provider?.mobile})');
  }

  Future<void> updateProvider(ProviderDataModel provider) async {
    _provider = provider;
    await _storage.write(
        key: _providerKey, value: jsonEncode(provider.toJson()));
    debugPrint(
        '💾 [AuthSession] Updated provider (ID: ${provider.id}, Type: ${provider.businessType}, Status: ${provider.status})');
  }

  Future<void> updateBusinessType(String businessType) async {
    if (_provider != null) {
      _provider = _provider!.copyWith(businessType: businessType);
      await _storage.write(
          key: _providerKey, value: jsonEncode(_provider!.toJson()));
      debugPrint(
          '💾 [AuthSession] Updated provider businessType to $businessType');
    }
  }

  Future<void> clearSession() async {
    _token = null;
    _tokenType = null;
    _provider = null;
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _tokenTypeKey);
    await _storage.delete(key: _providerKey);
    debugPrint('🗑️ [AuthSession] Cleared provider session');
  }
}
