import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/product_list_tile.dart';
import '../theme/app_theme.dart';
import 'product_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavoritesProvider>().loadFavorites();
    });
  }

  Future<void> _openProduct(int productId) async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: productId)));
    if (mounted) context.read<FavoritesProvider>().loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FavoritesProvider>();
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => provider.loadFavorites(),
        child: _buildBody(provider),
      ),
    );
  }

  Widget _buildBody(FavoritesProvider provider) {
    if (provider.isLoading && provider.favorites.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null) {
      return ListView(children: [
        Padding(padding: const EdgeInsets.all(24),
          child: Column(children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.danger),
            const SizedBox(height: 12),
            Text(provider.error!, textAlign: TextAlign.center),
          ])),
      ]);
    }
    if (provider.favorites.isEmpty) {
      return ListView(children: [
        Padding(padding: const EdgeInsets.all(48),
          child: Column(children: [
            Icon(Icons.star_border, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text('Aucun favori.\nAjoutez des produits depuis leur fiche.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall),
          ])),
      ]);
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: provider.favorites.length,
      itemBuilder: (context, index) {
        final product = provider.favorites[index];
        return ProductListTile(
          product: product,
          onTap: () => _openProduct(product.id),
          trailing: IconButton(
            icon: const Icon(Icons.star, color: AppColors.accent),
            onPressed: () => provider.removeFavorite(product.id),
          ),
        );
      },
    );
  }
}
