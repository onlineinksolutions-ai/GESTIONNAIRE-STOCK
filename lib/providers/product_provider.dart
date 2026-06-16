import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';

/// Gère le catalogue (chargement initial + pagination), la recherche filtrée,
/// et l'édition d'un produit sélectionné.
class ProductProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  // ── Catalogue ────────────────────────────────────────────────────
  final List<Product> _allProducts  = [];   // produits chargés côté app
  List<Product>       _displayed    = [];   // résultat filtré affiché
  bool   _isLoadingCatalogue        = false;
  bool   _isLoadingMore             = false;
  String? _catalogueError;
  int    _currentPage               = 0;
  int    _totalPages                = 1;
  String _searchQuery               = '';

  List<Product> get displayedProducts    => _displayed;
  bool          get isLoadingCatalogue   => _isLoadingCatalogue;
  bool          get isLoadingMore        => _isLoadingMore;
  String?       get catalogueError       => _catalogueError;
  bool          get hasMore              => _currentPage < _totalPages;
  int           get totalProducts        => _allProducts.length;

  // ── Produit sélectionné ──────────────────────────────────────────
  Product? _selectedProduct;
  bool     _isLoadingProduct = false;
  String?  _productError;
  bool     _isFavorite       = false;

  Product? get selectedProduct   => _selectedProduct;
  bool     get isLoadingProduct  => _isLoadingProduct;
  String?  get productError      => _productError;
  bool     get isFavorite        => _isFavorite;

  // ── Actions en cours ─────────────────────────────────────────────
  bool    _isUpdatingStock = false;
  bool    _isUpdatingPrice = false;
  bool    _isUpdatingPromo = false;
  String? _actionError;
  String? _actionSuccess;

  bool    get isUpdatingStock => _isUpdatingStock;
  bool    get isUpdatingPrice => _isUpdatingPrice;
  bool    get isUpdatingPromo => _isUpdatingPromo;
  String? get actionError     => _actionError;
  String? get actionSuccess   => _actionSuccess;

  // ── Debounce recherche ───────────────────────────────────────────
  Timer? _debounce;

  // ────────────────────────────────────────────────────────────────
  // Catalogue
  // ────────────────────────────────────────────────────────────────

  /// Chargement initial : première page du catalogue.
  Future<void> loadCatalogue() async {
    _allProducts.clear();
    _currentPage    = 0;
    _totalPages     = 1;
    _catalogueError = null;
    _isLoadingCatalogue = true;
    notifyListeners();

    await _fetchNextPage();

    _isLoadingCatalogue = false;
    notifyListeners();
  }

  /// Chargement progressif : page suivante (appelé au scroll vers le bas).
  Future<void> loadMore() async {
    if (_isLoadingMore || !hasMore) return;
    _isLoadingMore = true;
    notifyListeners();

    await _fetchNextPage();

    _isLoadingMore = false;
    notifyListeners();
  }

  Future<void> _fetchNextPage() async {
    try {
      final page   = _currentPage + 1;
      final result = await _api.listProducts(page: page, limit: 30);
      _allProducts.addAll(result.products);
      _currentPage = result.page;
      _totalPages  = result.totalPages;
      _applyFilter();
    } catch (e) {
      _catalogueError = e.toString().replaceFirst('ApiException: ', '');
    }
  }

  /// Filtre local (debounce intégré — appelez à chaque frappe).
  void setSearchQuery(String query) {
    _debounce?.cancel();
    _searchQuery = query.trim();
    // Si vide → afficher tout immédiatement
    if (_searchQuery.isEmpty) {
      _applyFilter();
      notifyListeners();
      return;
    }
    // Filtre local d'abord (instantané)
    _applyFilter();
    notifyListeners();
    // Puis requête API si la recherche ne couvre pas les produits non encore chargés
    if (hasMore) {
      _debounce = Timer(const Duration(milliseconds: 500), () async {
        try {
          final results = await _api.searchProducts(_searchQuery);
          // Fusionne les résultats API avec ce qu'on a déjà (sans doublon)
          for (final p in results) {
            if (!_allProducts.any((e) => e.id == p.id)) {
              _allProducts.add(p);
            }
          }
          _applyFilter();
          notifyListeners();
        } catch (_) {}
      });
    }
  }

  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      _displayed = List.of(_allProducts);
      return;
    }
    final q = _searchQuery.toLowerCase();
    _displayed = _allProducts.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.reference.toLowerCase().contains(q) ||
          p.id.toString() == _searchQuery;
    }).toList();
  }

  void clearSearch() {
    _debounce?.cancel();
    _searchQuery = '';
    _applyFilter();
    notifyListeners();
  }

  // ────────────────────────────────────────────────────────────────
  // Produit sélectionné
  // ────────────────────────────────────────────────────────────────

  Future<void> loadProduct(int productId) async {
    _isLoadingProduct = true;
    _productError     = null;
    _actionError      = null;
    _actionSuccess    = null;
    notifyListeners();

    try {
      _selectedProduct = await _api.getProduct(productId);
      _isFavorite      = await FavoritesService.isFavorite(productId);
    } catch (e) {
      _productError    = e.toString().replaceFirst('ApiException: ', '');
      _selectedProduct = null;
    } finally {
      _isLoadingProduct = false;
      notifyListeners();
    }
  }

  Future<void> updateStock({required String mode, required int value}) async {
    if (_selectedProduct == null) return;
    _isUpdatingStock = true;
    _actionError     = null;
    _actionSuccess   = null;
    notifyListeners();

    try {
      final newQty     = await _api.updateStock(productId: _selectedProduct!.id, mode: mode, value: value);
      _selectedProduct = _selectedProduct!.copyWith(quantity: newQty);
      _syncCatalogueProduct(_selectedProduct!);
      _actionSuccess   = 'Stock mis à jour : $newQty';
    } catch (e) {
      _actionError = e.toString().replaceFirst('ApiException: ', '');
    } finally {
      _isUpdatingStock = false;
      notifyListeners();
    }
  }

  Future<void> updatePrice(double newPriceTaxIncl) async {
    if (_selectedProduct == null) return;
    _isUpdatingPrice = true;
    _actionError     = null;
    _actionSuccess   = null;
    notifyListeners();

    try {
      final result     = await _api.updatePrice(productId: _selectedProduct!.id, priceTaxIncl: newPriceTaxIncl);
      _selectedProduct = _selectedProduct!.copyWith(
        price:         result['price'],
        priceTaxIncl:  result['price_tax_incl'],
        taxRate:       result['tax_rate'],
      );
      _syncCatalogueProduct(_selectedProduct!);
      _actionSuccess = 'Prix mis à jour';
    } catch (e) {
      _actionError = e.toString().replaceFirst('ApiException: ', '');
    } finally {
      _isUpdatingPrice = false;
      notifyListeners();
    }
  }

  Future<void> savePromotion({
    int?    specificPriceId,
    required String reductionType,
    required double reductionValue,
    String? dateFrom,
    String? dateTo,
  }) async {
    if (_selectedProduct == null) return;
    _isUpdatingPromo = true;
    _actionError     = null;
    _actionSuccess   = null;
    notifyListeners();

    try {
      final sp = await _api.saveSpecificPrice(
        productId:       _selectedProduct!.id,
        specificPriceId: specificPriceId,
        reductionType:   reductionType,
        reductionValue:  reductionValue,
        dateFrom:        dateFrom,
        dateTo:          dateTo,
      );
      _selectedProduct = _selectedProduct!.copyWith(specificPrice: sp);
      _actionSuccess   = 'Promotion enregistrée';
    } catch (e) {
      _actionError = e.toString().replaceFirst('ApiException: ', '');
    } finally {
      _isUpdatingPromo = false;
      notifyListeners();
    }
  }

  Future<void> deletePromotion() async {
    if (_selectedProduct?.specificPrice == null) return;
    _isUpdatingPromo = true;
    _actionError     = null;
    _actionSuccess   = null;
    notifyListeners();

    try {
      await _api.deleteSpecificPrice(_selectedProduct!.specificPrice!.id);
      _selectedProduct = _selectedProduct!.copyWith(clearSpecificPrice: true);
      _actionSuccess   = 'Promotion supprimée';
    } catch (e) {
      _actionError = e.toString().replaceFirst('ApiException: ', '');
    } finally {
      _isUpdatingPromo = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite() async {
    if (_selectedProduct == null) return;
    _isFavorite = await FavoritesService.toggleFavorite(_selectedProduct!.id);
    notifyListeners();
  }

  void clearActionMessages() {
    _actionError   = null;
    _actionSuccess = null;
  }

  /// Met à jour le produit dans la liste catalogue après une modification.
  void _syncCatalogueProduct(Product updated) {
    final idx = _allProducts.indexWhere((p) => p.id == updated.id);
    if (idx != -1) {
      _allProducts[idx] = updated;
      _applyFilter();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
