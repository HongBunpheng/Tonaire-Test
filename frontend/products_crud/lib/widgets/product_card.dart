import 'package:flutter/material.dart';
import 'package:products_crud/screens/edit_product_screen.dart';
import '../models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final void Function()? onDelete;

  const ProductCard({super.key, required this.product, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isOutOfStock = product.stock == 0;
    final purple = const Color(0xFFA259FF);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: purple.withOpacity(0.1)),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image Placeholder
          Container(
            width: 95,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(width: 20),

          // Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isOutOfStock ? 'Out of stock' : 'In stock: ${product.stock}',
                  style: TextStyle(
                    fontSize: 12,
                    color:
                        isOutOfStock
                            ? Colors.redAccent
                            : Colors.grey.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Price',
                  style: TextStyle(
                    fontSize: 12,
                    color: purple,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${product.price.toStringAsFixed(2)}\$',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: purple,
                  ),
                ),
              ],
            ),
          ),

          // Edit and Delete Icons
          Column(
            children: [
              IconButton(
                icon: Icon(Icons.edit, color: purple, size: 20),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditProductScreen(product: product),
                    ),
                  );
                },
              ),
              IconButton(
                icon: Icon(Icons.delete_outline, color: purple, size: 20),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder:
                        (_) => AlertDialog(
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
                  );
                  if (confirm == true && onDelete != null) {
                    onDelete!();
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
