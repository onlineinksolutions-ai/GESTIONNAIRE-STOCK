import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/promotions_provider.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../theme/app_constants.dart';
import 'product_detail_screen.dart';

class PromotionsScreen extends StatefulWidget {
  const PromotionsScreen({super.key});
  @override
  State<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends State<PromotionsScreen> {
  final _dateFormat    = DateFormat('dd/MM/yyyy HH:mm');
  final _apiDateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PromotionsProvider>().loadPromotions();
    });
  }

  String _formatDate(String date) {
    if (date == '0000-00-00 00:00:00' || date.isEmpty) return '—';
    try { return _dateFormat.format(_apiDateFormat.parse(date)); } catch (_) { return date; }
  }

  String _safeUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    return url.startsWith('//') ? 'https:$url' : url;
  }

  Future<void> _openProduct(int productId) async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: productId)));
    if (mounted) context.read<PromotionsProvider>().loadPromotions();
  }

  double _finalPrice(ActivePromotion promo) {
    if (promo.reductionType == 'percentage') {
      return promo.basePriceTaxIncl * (1 - promo.reductionValue / 100);
    }
    return (promo.basePriceTaxIncl - promo.reductionValue).clamp(0, double.infinity);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PromotionsProvider>();
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => provider.loadPromotions(),
        child: _buildBody(provider),
      ),
    );
  }

  Widget _buildBody(PromotionsProvider provider) {
    if (provider.isLoading && provider.promotions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null) {
      return ListView(children: [
        Padding(padding: const EdgeInsets.all(24), child: Column(children: [
          const Icon(Icons.error_outline, size: 48, color: AppColors.danger),
          const SizedBox(height: 12),
          Text(provider.error!, textAlign: TextAlign.center),
        ])),
      ]);
    }
    if (provider.promotions.isEmpty) {
      return ListView(children: [
        Padding(padding: const EdgeInsets.all(48), child: Column(children: [
          Icon(Icons.local_offer_outlined, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text('Aucune promotion active.', style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center),
        ])),
      ]);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      itemCount: provider.promotions.length,
      itemBuilder: (context, index) {
        final promo      = provider.promotions[index];
        final finalPrice = _finalPrice(promo);
        final imgUrl     = _safeUrl(promo.imageUrl);

        return Card(
          child: InkWell(
            onTap: () => _openProduct(promo.idProduct),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                // Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 56, height: 56,
                    child: imgUrl.isNotEmpty
                        ? CachedNetworkImage(imageUrl: imgUrl, fit: BoxFit.cover,
                            placeholder: (_, __) => Container(color: Colors.grey.shade100),
                            errorWidget: (_, __, ___) => _placeholder())
                        : _placeholder(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(promo.name, maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                            color: AppColors.accent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8)),
                        child: Text(
                          promo.reductionType == 'percentage'
                              ? '-${promo.reductionValue.toStringAsFixed(0)}%'
                              : AppConstants.formatDiscount(promo.reductionValue),
                          style: const TextStyle(fontWeight: FontWeight.bold,
                              color: AppColors.accent)),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Row(children: [
                      Text(AppConstants.formatPrice(promo.basePriceTaxIncl),
                          style: const TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: AppColors.textSecondary)),
                      const SizedBox(width: 8),
                      Text(AppConstants.formatPrice(finalPrice),
                          style: const TextStyle(fontWeight: FontWeight.bold,
                              color: AppColors.success, fontSize: 15)),
                    ]),
                    const SizedBox(height: 4),
                    Text('Du ${_formatDate(promo.dateFrom)} au ${_formatDate(promo.dateTo)}',
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis),
                  ]),
                ),
              ]),
            ),
          ),
        );
      },
    );
  }

  Widget _placeholder() => Container(color: Colors.grey.shade100,
      child: const Icon(Icons.local_offer_outlined, color: Colors.grey));
}
