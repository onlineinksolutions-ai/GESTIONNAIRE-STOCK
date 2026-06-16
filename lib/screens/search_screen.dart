import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../widgets/product_list_tile.dart';
import '../theme/app_theme.dart';
import 'product_detail_screen.dart';

/// Écran principal : catalogue complet au démarrage + filtre par recherche.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Chargement initial du catalogue dès l'ouverture
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProductProvider>();
      if (provider.displayedProducts.isEmpty && !provider.isLoadingCatalogue) {
        provider.loadCatalogue();
      }
    });
    // Pagination au scroll vers le bas
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        context.read<ProductProvider>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _openProduct(int productId) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: productId)));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      body: Column(
        children: [
          // ── Barre de recherche ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher par nom, référence ou ID…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          context.read<ProductProvider>().clearSearch();
                          setState(() {});
                        })
                    : null,
              ),
              onChanged: (v) {
                context.read<ProductProvider>().setSearchQuery(v);
                setState(() {});
              },
            ),
          ),

          // ── Compteur ────────────────────────────────────────────
          if (!provider.isLoadingCatalogue && provider.catalogueError == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _searchController.text.isEmpty
                      ? '${provider.displayedProducts.length} produit(s)${provider.hasMore ? " (chargement en cours…)" : ""}'
                      : '${provider.displayedProducts.length} résultat(s)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),

          // ── Chargement initial ──────────────────────────────────
          if (provider.isLoadingCatalogue && provider.displayedProducts.isEmpty)
            const Expanded(child: Center(child: CircularProgressIndicator())),

          // ── Erreur ─────────────────────────────────────────────
          if (provider.catalogueError != null && provider.displayedProducts.isEmpty)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: AppColors.danger),
                      const SizedBox(height: 12),
                      Text(provider.catalogueError!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                          onPressed: () => provider.loadCatalogue(),
                          child: const Text('Réessayer')),
                    ],
                  ),
                ),
              ),
            ),

          // ── Liste produits ──────────────────────────────────────
          if (!provider.isLoadingCatalogue || provider.displayedProducts.isNotEmpty)
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => provider.loadCatalogue(),
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: provider.displayedProducts.length +
                      (provider.isLoadingMore ? 1 : 0) +
                      (provider.displayedProducts.isEmpty && !provider.isLoadingCatalogue ? 1 : 0),
                  itemBuilder: (context, index) {
                    // Aucun résultat
                    if (provider.displayedProducts.isEmpty && !provider.isLoadingCatalogue) {
                      return const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: Text('Aucun produit trouvé.')),
                      );
                    }
                    // Spinner de pagination
                    if (index == provider.displayedProducts.length) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final product = provider.displayedProducts[index];
                    return ProductListTile(
                      product: product,
                      onTap: () => _openProduct(product.id),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
