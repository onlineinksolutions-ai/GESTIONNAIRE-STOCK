/// Représente un produit PrestaShop (vue simplifiée pour l'app mobile).
class Product {
  final int id;
  final String name;
  final String reference;
  final double price;          // HT — conservé pour les calculs internes
  final double priceTaxIncl;   // TTC — affiché à l'utilisateur
  final double taxRate;        // ex: 20.0 pour 20 %
  final int quantity;
  final bool active;
  final String? imageUrl;
  final SpecificPrice? specificPrice;

  Product({
    required this.id,
    required this.name,
    required this.reference,
    required this.price,
    required this.priceTaxIncl,
    required this.taxRate,
    required this.quantity,
    required this.active,
    this.imageUrl,
    this.specificPrice,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final priceHt  = (json['price'] as num?)?.toDouble() ?? 0.0;
    final taxRate  = (json['tax_rate'] as num?)?.toDouble() ?? 0.0;
    // Si price_tax_incl fourni par l'API on l'utilise, sinon on calcule
    final priceTtc = json['price_tax_incl'] != null
        ? (json['price_tax_incl'] as num).toDouble()
        : (priceHt * (1 + taxRate / 100));

    return Product(
      id:            json['id_product'] as int,
      name:          json['name']       as String? ?? '',
      reference:     json['reference']  as String? ?? '',
      price:         priceHt,
      priceTaxIncl:  double.parse(priceTtc.toStringAsFixed(2)),
      taxRate:       taxRate,
      quantity:      json['quantity']   as int?    ?? 0,
      active:        json['active']     as bool?   ?? true,
      imageUrl:      json['image_url']  as String?,
      specificPrice: json['specific_price'] != null
          ? SpecificPrice.fromJson(json['specific_price'] as Map<String, dynamic>)
          : null,
    );
  }

  Product copyWith({
    double?  price,
    double?  priceTaxIncl,
    double?  taxRate,
    int?     quantity,
    SpecificPrice? specificPrice,
    bool clearSpecificPrice = false,
  }) {
    return Product(
      id:           id,
      name:         name,
      reference:    reference,
      price:        price         ?? this.price,
      priceTaxIncl: priceTaxIncl  ?? this.priceTaxIncl,
      taxRate:      taxRate       ?? this.taxRate,
      quantity:     quantity      ?? this.quantity,
      active:       active,
      imageUrl:     imageUrl,
      specificPrice: clearSpecificPrice ? null : (specificPrice ?? this.specificPrice),
    );
  }
}

/// Représente une réduction (SpecificPrice) PrestaShop.
class SpecificPrice {
  final int id;
  final int? productId;
  final String reductionType;   // "percentage" ou "amount"
  final double reductionValue;
  final String dateFrom;
  final String dateTo;
  final double? priceAfterReduction;

  SpecificPrice({
    required this.id,
    this.productId,
    required this.reductionType,
    required this.reductionValue,
    required this.dateFrom,
    required this.dateTo,
    this.priceAfterReduction,
  });

  factory SpecificPrice.fromJson(Map<String, dynamic> json) {
    return SpecificPrice(
      id:                  json['id_specific_price']    as int,
      productId:           json['id_product']           as int?,
      reductionType:       json['reduction_type']       as String,
      reductionValue:      (json['reduction_value']     as num).toDouble(),
      dateFrom:            json['date_from']            as String? ?? '0000-00-00 00:00:00',
      dateTo:              json['date_to']              as String? ?? '0000-00-00 00:00:00',
      priceAfterReduction: (json['price_after_reduction'] as num?)?.toDouble(),
    );
  }

  bool get hasDateRange =>
      dateFrom != '0000-00-00 00:00:00' || dateTo != '0000-00-00 00:00:00';
}

/// Vue allégée pour la liste des promotions actives.
class ActivePromotion {
  final int    idSpecificPrice;
  final int    idProduct;
  final String name;
  final String reference;
  final double basePrice;
  final double basePriceTaxIncl;
  final String reductionType;
  final double reductionValue;
  final String dateFrom;
  final String dateTo;
  final String? imageUrl;

  ActivePromotion({
    required this.idSpecificPrice,
    required this.idProduct,
    required this.name,
    required this.reference,
    required this.basePrice,
    required this.basePriceTaxIncl,
    required this.reductionType,
    required this.reductionValue,
    required this.dateFrom,
    required this.dateTo,
    this.imageUrl,
  });

  factory ActivePromotion.fromJson(Map<String, dynamic> json) {
    return ActivePromotion(
      idSpecificPrice:  json['id_specific_price']    as int,
      idProduct:        json['id_product']           as int,
      name:             json['name']                 as String? ?? '',
      reference:        json['reference']            as String? ?? '',
      basePrice:        (json['base_price']          as num).toDouble(),
      basePriceTaxIncl: (json['base_price_tax_incl'] as num? ?? json['base_price'] as num).toDouble(),
      reductionType:    json['reduction_type']       as String,
      reductionValue:   (json['reduction_value']     as num).toDouble(),
      dateFrom:         json['date_from']            as String? ?? '0000-00-00 00:00:00',
      dateTo:           json['date_to']              as String? ?? '0000-00-00 00:00:00',
      imageUrl:         json['image_url']            as String?,
    );
  }
}

/// Résultat paginé retourné par l'action "list".
class ProductPage {
  final List<Product> products;
  final int page;
  final int totalPages;
  final int total;

  ProductPage({
    required this.products,
    required this.page,
    required this.totalPages,
    required this.total,
  });
}
