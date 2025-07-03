import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import '../widgets/product_card.dart';
import 'add_product_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> exportProductsToPDF(
    BuildContext context,
    List<Product> products,
  ) async {
    final PdfDocument document = PdfDocument();
    final page = document.pages.add();

    page.graphics.drawString(
      'Product Report',
      PdfStandardFont(PdfFontFamily.helvetica, 18, style: PdfFontStyle.bold),
      bounds: const Rect.fromLTWH(0, 0, 500, 30),
    );

    double y = 40;
    for (final product in products) {
      final line =
          '• ${product.name} - \$${product.price.toStringAsFixed(2)} - Stock: ${product.stock}';
      page.graphics.drawString(
        line,
        PdfStandardFont(PdfFontFamily.helvetica, 12),
        bounds: Rect.fromLTWH(0, y, 500, 20),
      );
      y += 20;
    }

    final List<int> bytes = await document.save();
    document.dispose();

    // ✅ Save in app-safe folder — works without permission
    final directory = await getApplicationDocumentsDirectory();
    final filePath = '${directory.path}/product_report.pdf';
    final file = File(filePath);
    await file.writeAsBytes(bytes, flush: true);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('✅ PDF saved: $filePath')));

    await OpenFile.open(filePath);
  }

  Future<void> _loadProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      await Provider.of<ProductProvider>(
        context,
        listen: false,
      ).fetchProducts(page: 1);
    } catch (e) {
      setState(() => errorMessage = '⚠ Failed to load products');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _confirmDelete(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (_) => Theme(
            data: Theme.of(context).copyWith(
              dialogBackgroundColor: Color(0xFFFFF0F0), // Light pink
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: Color(0xFFA259FF), // Purple text for buttons
                ),
              ),
            ),
            child: AlertDialog(
              title: const Text('Delete Product'),
              content: const Text(
                'Are you sure you want to delete this product?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Delete'),
                ),
              ],
            ),
          ),
    );

    if (confirm == true) {
      await Provider.of<ProductProvider>(
        context,
        listen: false,
      ).deleteProduct(id);
      _loadProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductProvider>(context);
    final products = provider.products;
    final purple = const Color(0xFFA259FF);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(25, 25, 25, 21),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔍 Search and 🧾 Export
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: purple.withOpacity(0.3),
                              width: 1.4,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: TextField(
                            onChanged: (value) {
                              Provider.of<ProductProvider>(
                                context,
                                listen: false,
                              ).updateSearch(value);
                            },
                            decoration: InputDecoration(
                              prefixIcon: Icon(
                                Icons.search,
                                color: purple.withOpacity(0.3),
                              ),
                              hintText: 'Search...',
                              hintStyle: const TextStyle(color: Colors.black45),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        height: 48,
                        width: 48,
                        decoration: BoxDecoration(
                          color: purple.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.picture_as_pdf, size: 20),
                          color: purple,
                          tooltip: 'Export PDF',
                          onPressed: () {
                            final products =
                                Provider.of<ProductProvider>(
                                  context,
                                  listen: false,
                                ).products;
                            exportProductsToPDF(context, products);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'All Products',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      PopupMenuButton<String>(
                        color: Color.fromARGB(255, 192, 148, 251),
                        icon: const Icon(
                          Icons.format_line_spacing,
                          size: 24,
                          color: Colors.black87,
                        ),
                        onSelected: (value) {
                          switch (value) {
                            case 'Price ↑':
                              provider.updateSort('PRICE', 'asc');
                              break;
                            case 'Price ↓':
                              provider.updateSort('PRICE', 'desc');
                              break;
                            case 'Stock ↑':
                              provider.updateSort('STOCK', 'asc');
                              break;
                            case 'Stock ↓':
                              provider.updateSort('STOCK', 'desc');
                              break;
                          }
                        },
                        itemBuilder:
                            (_) => const [
                              PopupMenuItem(
                                value: 'Price ↑',
                                child: Text('Price Highest to Lowest'),
                              ),
                              PopupMenuItem(
                                value: 'Price ↓',
                                child: Text('Price Lowest to Highest'),
                              ),
                              PopupMenuItem(
                                value: 'Stock ↑',
                                child: Text('Stock Highest to Lowest'),
                              ),
                              PopupMenuItem(
                                value: 'Stock ↓',
                                child: Text('Stock Lowest to Highest'),
                              ),
                            ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${provider.totalCount} products found',
                    style: TextStyle(color: purple, fontSize: 13),
                  ),
                ],
              ),
            ),

            Expanded(
              child:
                  isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : errorMessage != null
                      ? Center(child: Text(errorMessage!))
                      : RefreshIndicator(
                        color: Color(0xFFA259FF),
                        onRefresh:
                            () => provider.fetchProducts(
                              page: provider.currentPage,
                            ),
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: products.length,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 16),
                          itemBuilder: (_, index) {
                            final product = products[index];
                            return ProductCard(
                              product: product,
                              onDelete: () => _confirmDelete(product.id),
                            );
                          },
                        ),
                      ),
            ),

            const SizedBox(height: 8),

            // Pagination
            Consumer<ProductProvider>(
              builder: (_, provider, __) {
                final current = provider.currentPage;
                final total = provider.totalPages;
                List<Widget> pageButtons = List.generate(
                  total,
                  (i) => GestureDetector(
                    onTap: () => provider.goToPage(i + 1),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color:
                            current == i + 1
                                ? purple.withOpacity(0.8)
                                : purple.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );

                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      color: purple,
                      onPressed:
                          current > 1
                              ? () => provider.goToPage(current - 1)
                              : null,
                    ),
                    ...pageButtons,
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      color: purple,
                      onPressed:
                          current < total
                              ? () => provider.goToPage(current + 1)
                              : null,
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        height: 80,
        padding: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [purple.withOpacity(0.01), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -10,
              child: GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    PageRouteBuilder(
                      transitionDuration: const Duration(milliseconds: 600),
                      pageBuilder:
                          (_, __, ___) => Material(
                            type: MaterialType.transparency,
                            child: const AddProductScreen(),
                          ),
                      transitionsBuilder: (_, animation, __, child) {
                        return SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 1),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOut,
                            ),
                          ),
                          child: child,
                        );
                      },
                    ),
                  );
                  _loadProducts();
                },
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: purple.withOpacity(0.1),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(Icons.arrow_drop_up, size: 28, color: purple),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Text(
                  'Create New Product',
                  style: TextStyle(
                    color: purple,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
