class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final int categoryId;
  final String categoryName;
  final String imageUrl;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.categoryId,
    required this.categoryName,
    required this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      price: (json['price'] as num).toDouble(),
      categoryId: json['category_id'],
      categoryName: json['category_name'],
      imageUrl: json['image_url'] ?? '',
    );
  }
}
