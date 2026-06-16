import 'package:shared_preferences/shared_preferences.dart';

/// Gère la liste des IDs produits marqués comme favoris (stockage local).
class FavoritesService {
  static const _key = 'favorite_product_ids';

  /// Récupère la liste des IDs favoris.
  static Future<List<int>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    return list.map(int.parse).toList();
  }

  /// Ajoute un produit aux favoris.
  static Future<void> addFavorite(int productId) async {
    final ids = await getFavoriteIds();
    if (!ids.contains(productId)) {
      ids.add(productId);
      await _save(ids);
    }
  }

  /// Retire un produit des favoris.
  static Future<void> removeFavorite(int productId) async {
    final ids = await getFavoriteIds();
    ids.remove(productId);
    await _save(ids);
  }

  /// Bascule l'état favori d'un produit. Retourne le nouvel état (true = favori).
  static Future<bool> toggleFavorite(int productId) async {
    final ids = await getFavoriteIds();
    if (ids.contains(productId)) {
      ids.remove(productId);
      await _save(ids);
      return false;
    } else {
      ids.add(productId);
      await _save(ids);
      return true;
    }
  }

  /// Vérifie si un produit est favori.
  static Future<bool> isFavorite(int productId) async {
    final ids = await getFavoriteIds();
    return ids.contains(productId);
  }

  static Future<void> _save(List<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids.map((e) => e.toString()).toList());
  }
}
