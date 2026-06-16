import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';

/// Gère la liste des promotions actives.
class PromotionsProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<ActivePromotion> _promotions = [];
  bool _isLoading = false;
  String? _error;

  List<ActivePromotion> get promotions => _promotions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadPromotions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _promotions = await _api.getActivePromotions();
    } catch (e) {
      _error = e.toString().replaceFirst('ApiException: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
