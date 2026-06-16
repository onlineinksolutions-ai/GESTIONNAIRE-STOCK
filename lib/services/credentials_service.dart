import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Gère le stockage sécurisé des identifiants de connexion à la boutique.
class CredentialsService {
  static const _storage = FlutterSecureStorage();

  static const _keyShopUrl = 'shop_url';
  static const _keyApiKey = 'api_key';

  /// Sauvegarde l'URL de la boutique et la clé API.
  static Future<void> saveCredentials({required String shopUrl, required String apiKey}) async {
    // Normalisation : on retire le slash final s'il existe
    final normalizedUrl = shopUrl.endsWith('/') ? shopUrl.substring(0, shopUrl.length - 1) : shopUrl;
    await _storage.write(key: _keyShopUrl, value: normalizedUrl);
    await _storage.write(key: _keyApiKey, value: apiKey);
  }

  /// Récupère l'URL de la boutique (sans slash final), ou null si non configurée.
  static Future<String?> getShopUrl() async {
    return _storage.read(key: _keyShopUrl);
  }

  /// Récupère la clé API, ou null si non configurée.
  static Future<String?> getApiKey() async {
    return _storage.read(key: _keyApiKey);
  }

  /// Vérifie si des identifiants sont enregistrés.
  static Future<bool> hasCredentials() async {
    final url = await getShopUrl();
    final key = await getApiKey();
    return url != null && url.isNotEmpty && key != null && key.isNotEmpty;
  }

  /// Supprime les identifiants enregistrés (déconnexion).
  static Future<void> clear() async {
    await _storage.delete(key: _keyShopUrl);
    await _storage.delete(key: _keyApiKey);
  }

  /// Construit l'URL complète de l'API à partir de l'URL de boutique.
  static Future<String?> getApiBaseUrl() async {
    final shopUrl = await getShopUrl();
    if (shopUrl == null) return null;
    return '$shopUrl/module/mystockapp/api';
  }
}
