import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';
import '../screens/product_form_sheet.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onDelete;

  const ProductCard({super.key, required this.product, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final purple = const Color(0xFFA259FF);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
        ],
      ),
      child: Row(
        children: [
          // IMAGE
          CachedNetworkImage(
            imageUrl: product.imageUrl,
            width: 70,
            height: 70,
            fit: BoxFit.cover,
            placeholder:
                (_, __) => Container(
                  color: Colors.grey.shade300,
                  width: 70,
                  height: 70,
                ),
            errorWidget:
                (_, __, ___) => Container(
                  color: Colors.grey.shade300,
                  width: 70,
                  height: 70,
                  child: const Icon(Icons.image),
                ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Khmer',
                  ),
                ),
                Text(
                  product.categoryName,
                  style: const TextStyle(fontSize: 12, fontFamily: 'Khmer'),
                ),
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: TextStyle(color: purple, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => ProductFormSheet(product: product),
              );

              if (result == true) {
                context.read<ProductProvider>().fetchProducts();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
