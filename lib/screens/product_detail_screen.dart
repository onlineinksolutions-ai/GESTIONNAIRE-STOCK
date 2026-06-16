import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/product_provider.dart';
import '../widgets/stock_editor_widget.dart';
import '../widgets/price_editor_widget.dart';
import '../widgets/promotion_editor_widget.dart';
import '../theme/app_theme.dart';
import '../theme/app_constants.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProduct(widget.productId);
    });
  }

  void _showMessageIfNeeded(ProductProvider provider) {
    if (provider.actionSuccess != null) {
      final msg = provider.actionSuccess!;
      provider.clearActionMessages();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(msg),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2)));
      });
    }
    if (provider.actionError != null) {
      final msg = provider.actionError!;
      provider.clearActionMessages();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(msg),
            backgroundColor: AppColors.danger,
            duration: const Duration(seconds: 3)));
      });
    }
  }

  /// Corrige les URL protocol-relative (//...) → https://...
  String _safeUrl(String url) =>
      url.startsWith('//') ? 'https:$url' : url;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    _showMessageIfNeeded(provider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fiche produit'),
        actions: [
          if (provider.selectedProduct != null)
            IconButton(
              icon: Icon(provider.isFavorite ? Icons.star : Icons.star_border,
                  color: provider.isFavorite ? AppColors.accent : Colors.white),
              onPressed: () => provider.toggleFavorite(),
            ),
        ],
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(ProductProvider provider) {
    if (provider.isLoadingProduct) return const Center(child: CircularProgressIndicator());

    if (provider.productError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.danger),
            const SizedBox(height: 12),
            Text(provider.productError!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
                onPressed: () => provider.loadProduct(widget.productId),
                child: const Text('Réessayer')),
          ]),
        ),
      );
    }

    final product = provider.selectedProduct;
    if (product == null) return const Center(child: Text('Produit introuvable'));

    return RefreshIndicator(
      onRefresh: () => provider.loadProduct(widget.productId),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── En-tête produit ─────────────────────────────────────
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image grande
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 96, height: 96,
                      child: _buildProductImage(product.imageUrl, 96),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name,
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 6),
                        Text('Réf : ${product.reference.isNotEmpty ? product.reference : "—"}',
                            style: Theme.of(context).textTheme.bodySmall),
                        Text('ID produit : ${product.id}',
                            style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Text(
                          AppConstants.formatPrice(product.priceTaxIncl),
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold,
                              color: AppColors.primary),
                        ),
                        if (!product.active)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                  color: AppColors.danger.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6)),
                              child: const Text('Produit désactivé',
                                  style: TextStyle(color: AppColors.danger,
                                      fontSize: 12, fontWeight: FontWeight.w600)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          StockEditorWidget(
            currentQuantity: product.quantity,
            isUpdating:      provider.isUpdatingStock,
            onUpdate: (mode, value) => provider.updateStock(mode: mode, value: value),
          ),
          const SizedBox(height: 12),

          PriceEditorWidget(
            currentPriceTaxIncl: product.priceTaxIncl,
            isUpdating:          provider.isUpdatingPrice,
            onUpdate:            (price) => provider.updatePrice(price),
          ),
          const SizedBox(height: 12),

          PromotionEditorWidget(
            specificPrice: product.specificPrice,
            basePrice:     product.priceTaxIncl,
            isUpdating:    provider.isUpdatingPromo,
            onSave: ({specificPriceId, required reductionType,
                required reductionValue, dateFrom, dateTo}) {
              provider.savePromotion(
                specificPriceId: specificPriceId,
                reductionType:   reductionType,
                reductionValue:  reductionValue,
                dateFrom:        dateFrom,
                dateTo:          dateTo,
              );
            },
            onDelete: () => provider.deletePromotion(),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildProductImage(String? url, double size) {
    if (url == null || url.isEmpty) {
      return Container(
        color: Colors.grey.shade100,
        child: Icon(Icons.inventory_2_outlined, size: size * 0.4, color: Colors.grey),
      );
    }
    final safeUrl = _safeUrl(url);
    return CachedNetworkImage(
      imageUrl: safeUrl,
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(
        color: Colors.grey.shade100,
        child: const Center(child: CircularProgressIndicator(strokeWidth: 1.5)),
      ),
      errorWidget: (_, __, ___) => Container(
        color: Colors.grey.shade100,
        child: Icon(Icons.image_not_supported_outlined, size: size * 0.4, color: Colors.grey),
      ),
    );
  }
}
