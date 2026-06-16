import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';

/// Gère la liste des produits favoris (chargement et rafraîchissement).
class FavoritesProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<Product> _favorites = [];
  bool _isLoading = false;
  String? _error;

  List<Product> get favorites => _favorites;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Charge les produits favoris depuis l'API en se basant sur les IDs stockés localement.
  Future<void> loadFavorites() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final ids = await FavoritesService.getFavoriteIds();
      _favorites = await _api.getProductsByIds(ids);
    } catch (e) {
      _error = e.toString().replaceFirst('ApiException: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Retire un produit des favoris et met à jour la liste affichée.
  Future<void> removeFavorite(int productId) async {
    await FavoritesService.removeFavorite(productId);
    _favorites = _favorites.where((p) => p.id != productId).toList();
    notifyListeners();
  }
}
