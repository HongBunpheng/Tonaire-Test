import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';

class EditProductScreen extends StatefulWidget {
  final Product product;

  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late String name;
  late String price;
  String? stock;
  bool isInStock = true;
  File? image;

  final purple = const Color(0xFFA259FF);

  @override
  void initState() {
    super.initState();
    name = widget.product.name;
    price = widget.product.price.toString();
    stock = widget.product.stock.toString();
  }

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => image = File(picked.path));
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final updatedName = name;
      final updatedPrice = double.tryParse(price) ?? 0;
      final updatedStock =
          isInStock
              ? int.tryParse(stock ?? '') ?? 0
              : 0; // If out of stock, force 0

      await Provider.of<ProductProvider>(context, listen: false).updateProduct(
        widget.product.id,
        updatedName,
        updatedPrice,
        updatedStock,
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false, // <--- disable default back button
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Cancel",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
            const Text(
              "Edit Product",
              style: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 60), // Filler to balance the Row
          ],
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: 150,
                  width: 250,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.camera_alt_outlined,
                      size: 40,
                      color: Colors.black54,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 34),
              buildLabel('Name'),
              const SizedBox(height: 8),
              buildInput(
                hint: 'Enter',
                initialValue: name,
                onChanged: (val) => name = val,
              ),

              const SizedBox(height: 16),
              buildLabel('Price'),
              const SizedBox(height: 8),
              buildInput(
                hint: 'Enter',
                keyboardType: TextInputType.number,
                initialValue: price,
                onChanged: (val) => price = val,
              ),

              const SizedBox(height: 16),
              buildLabel('Stock'),
              const SizedBox(height: 8),
              buildInput(
                hint: 'Enter',
                keyboardType: TextInputType.number,
                initialValue: stock ?? '',
                enabled: isInStock,
                onChanged: (val) => stock = val,
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Radio<bool>(
                    value: true,
                    groupValue: isInStock,
                    activeColor: purple,
                    onChanged: (val) => setState(() => isInStock = val!),
                  ),
                  const Text("In stock"),
                  const SizedBox(width: 16),
                  Radio<bool>(
                    value: false,
                    groupValue: isInStock,
                    activeColor: purple,
                    onChanged: (val) => setState(() => isInStock = val!),
                  ),
                  const Text("Out of stock"),
                ],
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _submitForm,
                  child: const Text(
                    'Save Changes',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildLabel(String text) => Align(
    alignment: Alignment.centerLeft,
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
  );

  Widget buildInput({
    required String hint,
    required String initialValue,
    TextInputType keyboardType = TextInputType.text,
    required Function(String) onChanged,
    bool enabled = true,
  }) {
    return TextFormField(
      initialValue: initialValue,
      enabled: enabled,
      keyboardType: keyboardType,
      validator:
          (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: const Color(0xFFA259FF).withOpacity(0.5),
          fontWeight: FontWeight.w400,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFA259FF), width: 1.6),
          borderRadius: BorderRadius.circular(14),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: const Color(0xFFA259FF).withOpacity(0.4),
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onChanged: onChanged,
    );
  }
}
