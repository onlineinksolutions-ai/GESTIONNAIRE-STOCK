import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import 'credentials_service.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});
  @override
  String toString() => message;
}

class ApiService {
  Future<Map<String, String>> _headers() async {
    final apiKey = await CredentialsService.getApiKey();
    if (apiKey == null) throw ApiException('Aucune clé API configurée.');
    return {'Content-Type': 'application/json', 'X-Api-Key': apiKey};
  }

  Future<Uri> _buildUri(String action, [Map<String, String>? params]) async {
    final base = await CredentialsService.getApiBaseUrl();
    if (base == null) throw ApiException('Boutique non configurée.');
    return Uri.parse(base).replace(queryParameters: {'action': action, ...(params ?? {})});
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException('Réponse invalide du serveur (code ${response.statusCode}).',
          statusCode: response.statusCode);
    }
    if (response.statusCode == 401) {
      throw ApiException('Clé API invalide.', statusCode: 401);
    }
    if (body['success'] != true) {
      throw ApiException(
          body['error']?.toString() ?? 'Erreur inconnue (code ${response.statusCode}).',
          statusCode: response.statusCode);
    }
    return body;
  }

  Future<bool> testConnection({required String shopUrl, required String apiKey}) async {
    final normalized = shopUrl.endsWith('/') ? shopUrl.substring(0, shopUrl.length - 1) : shopUrl;
    final uri = Uri.parse('$normalized/module/mystockapp/api')
        .replace(queryParameters: {'action': 'list', 'page': '1', 'limit': '1'});
    try {
      final response = await http
          .get(uri, headers: {'Content-Type': 'application/json', 'X-Api-Key': apiKey})
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 401) throw ApiException('Clé API invalide.', statusCode: 401);
      if (response.statusCode != 200) throw ApiException('Impossible de joindre la boutique (code ${response.statusCode}).');
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return body['success'] == true;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Connexion impossible : vérifiez l\'URL de votre boutique.');
    }
  }

  /// Catalogue paginé (tous les produits actifs, triés par nom).
  Future<ProductPage> listProducts({int page = 1, int limit = 30}) async {
    final uri     = await _buildUri('list', {'page': page.toString(), 'limit': limit.toString()});
    final headers = await _headers();
    final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 20));
    final body    = _handleResponse(response);

    final List<dynamic> data = body['data'] as List<dynamic>;
    final pagination         = body['pagination'] as Map<String, dynamic>;

    return ProductPage(
      products:    data.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList(),
      page:        pagination['page']        as int,
      totalPages:  pagination['total_pages'] as int,
      total:       pagination['total']       as int,
    );
  }

  /// Recherche par nom / référence / ID.
  Future<List<Product>> searchProducts(String query) async {
    final uri     = await _buildUri('search', {'q': query});
    final headers = await _headers();
    final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 15));
    final body    = _handleResponse(response);
    return (body['data'] as List<dynamic>)
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Fiche complète d'un produit.
  Future<Product> getProduct(int id) async {
    final uri     = await _buildUri('product', {'id': id.toString()});
    final headers = await _headers();
    final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 15));
    final body    = _handleResponse(response);
    return Product.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// Favoris : récupération groupée.
  Future<List<Product>> getProductsByIds(List<int> ids) async {
    if (ids.isEmpty) return [];
    final uri     = await _buildUri('products_by_ids');
    final headers = await _headers();
    final response = await http
        .post(uri, headers: headers, body: jsonEncode({'ids': ids}))
        .timeout(const Duration(seconds: 15));
    final body = _handleResponse(response);
    return (body['data'] as List<dynamic>)
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Modification du stock.
  Future<int> updateStock({required int productId, required String mode, required int value}) async {
    final uri     = await _buildUri('update_stock');
    final headers = await _headers();
    final response = await http
        .post(uri, headers: headers,
            body: jsonEncode({'id_product': productId, 'mode': mode, 'value': value}))
        .timeout(const Duration(seconds: 15));
    final body = _handleResponse(response);
    return (body['data'] as Map<String, dynamic>)['quantity'] as int;
  }

  /// Modification du prix — envoie le prix TTC, le module convertit en HT.
  Future<Map<String, double>> updatePrice({required int productId, required double priceTaxIncl}) async {
    final uri     = await _buildUri('update_price');
    final headers = await _headers();
    final response = await http
        .post(uri, headers: headers,
            body: jsonEncode({'id_product': productId, 'price_tax_incl': priceTaxIncl}))
        .timeout(const Duration(seconds: 15));
    final body = _handleResponse(response);
    final d    = body['data'] as Map<String, dynamic>;
    return {
      'price':          (d['price']          as num).toDouble(),
      'price_tax_incl': (d['price_tax_incl'] as num).toDouble(),
      'tax_rate':       (d['tax_rate']        as num).toDouble(),
    };
  }

  /// Crée ou met à jour une promotion.
  Future<SpecificPrice> saveSpecificPrice({
    required int    productId,
    int?            specificPriceId,
    required String reductionType,
    required double reductionValue,
    String?         dateFrom,
    String?         dateTo,
  }) async {
    final uri     = await _buildUri('specific_price_save');
    final headers = await _headers();
    final response = await http
        .post(uri, headers: headers,
            body: jsonEncode({
              'id_product':       productId,
              'id_specific_price': specificPriceId,
              'reduction_type':   reductionType,
              'reduction_value':  reductionValue,
              'date_from':        dateFrom ?? '0000-00-00 00:00:00',
              'date_to':          dateTo   ?? '0000-00-00 00:00:00',
            }))
        .timeout(const Duration(seconds: 15));
    final body = _handleResponse(response);
    return SpecificPrice.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// Supprime une promotion.
  Future<void> deleteSpecificPrice(int specificPriceId) async {
    final uri     = await _buildUri('specific_price_delete');
    final headers = await _headers();
    final response = await http
        .post(uri, headers: headers,
            body: jsonEncode({'id_specific_price': specificPriceId}))
        .timeout(const Duration(seconds: 15));
    _handleResponse(response);
  }

  /// Liste des promotions actives.
  Future<List<ActivePromotion>> getActivePromotions() async {
    final uri     = await _buildUri('active_promotions');
    final headers = await _headers();
    final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 15));
    final body    = _handleResponse(response);
    return (body['data'] as List<dynamic>)
        .map((e) => ActivePromotion.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
