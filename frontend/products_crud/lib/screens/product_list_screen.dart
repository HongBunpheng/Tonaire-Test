import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';
import '../providers/category_provider.dart';
import '../widgets/product_card.dart';
import '../screens/category_screen.dart';
import '../screens/product_form_sheet.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ScrollController _scrollController = ScrollController();
  final purple = const Color(0xFFA259FF);

  @override
  void initState() {
    super.initState();

    final provider = context.read<ProductProvider>();
    provider.fetchProducts();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !provider.loading &&
          provider.hasMore) {
        provider.fetchProducts(loadMore: true);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productProv = context.watch<ProductProvider>();
    final categoryProv = context.watch<CategoryProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FC),

      // 🔝 APP BAR
      appBar: AppBar(
        title: const Text('Products'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.category_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CategoryScreen()),
              );
            },
          ),
        ],
      ),

      // ➕ ADD PRODUCT
      floatingActionButton: FloatingActionButton(
        backgroundColor: purple,
        child: const Icon(Icons.add),
        onPressed: () async {
          final ok = await showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => const ProductFormSheet(),
          );

          if (ok == true) {
            context.read<ProductProvider>().fetchProducts();
          }
        },
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔍 SEARCH
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: TextField(
                onChanged: productProv.onSearchChanged,
                decoration: const InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: Icon(Icons.search),
                  border: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // 🏷 CATEGORY FILTER
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  isExpanded: true,
                  value: productProv.categoryId,
                  hint: const Text('All Categories'),
                  items:
                      categoryProv.categories
                          .map(
                            (c) => DropdownMenuItem<int>(
                              value: c['id'],
                              child: Text(c['name']),
                            ),
                          )
                          .toList(),
                  onChanged: productProv.filterByCategory,
                ),
              ),
            ),

            const SizedBox(height: 8),

            // 🔃 SORT
            Align(
              alignment: Alignment.centerRight,
              child: PopupMenuButton<String>(
                icon: Icon(Icons.sort, color: purple),
                onSelected: productProv.updateSort,
                itemBuilder:
                    (_) => const [
                      PopupMenuItem(value: 'name', child: Text('Sort by name')),
                      PopupMenuItem(
                        value: 'price',
                        child: Text('Sort by price'),
                      ),
                    ],
              ),
            ),

            const SizedBox(height: 8),

            // 📦 PRODUCT LIST + PAGINATION
            Expanded(
              child:
                  productProv.products.isEmpty && productProv.loading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.separated(
                        controller: _scrollController,
                        itemCount:
                            productProv.products.length +
                            (productProv.hasMore ? 1 : 0),
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          if (index == productProv.products.length) {
                            return const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }

                          final product = productProv.products[index];
                          return ProductCard(
                            product: product,
                            onDelete: () {
                              context.read<ProductProvider>().deleteProduct(
                                product.id,
                              );
                            },
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
