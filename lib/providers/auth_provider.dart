import 'package:flutter/foundation.dart';
import '../services/credentials_service.dart';
import '../services/api_service.dart';

/// Gère l'état de connexion à la boutique.
class AuthProvider extends ChangeNotifier {
  bool _isLoading = true;
  bool _isAuthenticated = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _checkExistingCredentials();
  }

  Future<void> _checkExistingCredentials() async {
    _isAuthenticated = await CredentialsService.hasCredentials();
    _isLoading = false;
    notifyListeners();
  }

  /// Tente de se connecter avec une URL de boutique et une clé API.
  /// Retourne true si succès.
  Future<bool> login({required String shopUrl, required String apiKey}) async {
    _errorMessage = null;
    _isLoading = true;
    notifyListeners();

    try {
      final api = ApiService();
      final ok = await api.testConnection(shopUrl: shopUrl, apiKey: apiKey);

      if (ok) {
        await CredentialsService.saveCredentials(shopUrl: shopUrl, apiKey: apiKey);
        _isAuthenticated = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Connexion refusée par le serveur.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('ApiException: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Déconnexion : efface les identifiants enregistrés.
  Future<void> logout() async {
    await CredentialsService.clear();
    _isAuthenticated = false;
    notifyListeners();
  }
}
