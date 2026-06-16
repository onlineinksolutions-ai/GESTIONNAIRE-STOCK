import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../theme/app_constants.dart';

class ProductListTile extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final Widget? trailing;

  const ProductListTile({super.key, required this.product, required this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    final hasPromo = product.specificPrice != null;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            // ── Image produit ──────────────────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 60,
                height: 60,
                child: _buildImage(product.imageUrl),
              ),
            ),
            const SizedBox(width: 12),
            // ── Infos ──────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Réf: ${product.reference.isNotEmpty ? product.reference : "—"} · ID ${product.id}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Row(children: [
                    Text(
                      AppConstants.formatPrice(product.priceTaxIncl),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (hasPromo) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.local_offer, size: 13, color: AppColors.accent),
                    ],
                    const SizedBox(width: 10),
                    Icon(Icons.inventory_2,
                        size: 13,
                        color: product.quantity > 0 ? AppColors.success : AppColors.danger),
                    const SizedBox(width: 3),
                    Text('${product.quantity}',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: product.quantity > 0 ? AppColors.success : AppColors.danger)),
                  ]),
                ],
              ),
            ),
            if (trailing != null) trailing!
            else const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ]),
        ),
      ),
    );
  }

  /// Charge l'image depuis une URL absolue, avec fallback icône.
  Widget _buildImage(String? url) {
    if (url == null || url.isEmpty) return _placeholder();

    // Corrige les URLs protocol-relative ("//monsite.com/...") → "https://..."
    final safeUrl = url.startsWith('//') ? 'https:$url' : url;

    return CachedNetworkImage(
      imageUrl: safeUrl,
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(
        color: Colors.grey.shade100,
        child: const Center(
          child: SizedBox(width: 18, height: 18,
              child: CircularProgressIndicator(strokeWidth: 1.5)),
        ),
      ),
      errorWidget: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() => Container(
    color: Colors.grey.shade100,
    child: const Icon(Icons.inventory_2_outlined, color: Colors.grey),
  );
}
