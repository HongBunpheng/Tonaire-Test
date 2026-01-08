import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/category_provider.dart';
import '../services/api_service.dart';

class ProductFormSheet extends StatefulWidget {
  final Product? product; // null = add, not null = edit
  const ProductFormSheet({super.key, this.product});

  @override
  State<ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<ProductFormSheet> {
  late TextEditingController nameCtrl;
  late TextEditingController descCtrl;
  late TextEditingController priceCtrl;
  int? categoryId;

  final purple = const Color(0xFFA259FF);

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.product?.name ?? '');
    descCtrl = TextEditingController(text: widget.product?.description ?? '');
    priceCtrl = TextEditingController(
      text: widget.product?.price.toString() ?? '',
    );
    categoryId = widget.product?.categoryId;
  }

  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoryProvider>().categories;

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 50,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF8F8FC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // drag indicator
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            Text(
              widget.product == null ? 'Add Product' : 'Edit Product',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: nameCtrl,
              decoration: _inputStyle('Product name', Icons.shopping_bag),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: descCtrl,
              maxLines: 2,
              decoration: _inputStyle('Description', Icons.description),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              decoration: _inputStyle('Price', Icons.attach_money),
            ),

            const SizedBox(height: 14),

            DropdownButtonFormField<int>(
              value: categoryId,
              decoration: _inputStyle('Category', Icons.category),
              items:
                  categories
                      .map(
                        (c) => DropdownMenuItem<int>(
                          value: c['id'],
                          child: Text(c['name']),
                        ),
                      )
                      .toList(),
              onChanged: (v) => setState(() => categoryId = v),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  if (nameCtrl.text.isEmpty ||
                      priceCtrl.text.isEmpty ||
                      categoryId == null)
                    return;

                  final data = {
                    'name': nameCtrl.text,
                    'description': descCtrl.text,
                    'price': double.parse(priceCtrl.text),
                    'category_id': categoryId,
                    'image_url': '',
                  };

                  if (widget.product == null) {
                    await ApiService.post('/products', data);
                  } else {
                    await ApiService.put(
                      '/products/${widget.product!.id}',
                      data,
                    );
                  }

                  Navigator.pop(context, true);
                },
                child: Text(
                  widget.product == null ? 'Create Product' : 'Update Product',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
