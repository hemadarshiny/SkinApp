class Product {
  final String name;
  final String type;
  final String price;
  final String url;
  final String? cleanIngreds;

  Product({
    required this.name,
    required this.type,
    required this.price,
    required this.url,
    this.cleanIngreds,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      name: json['product_name'] ?? 'Unknown',
      type: json['product_type'] ?? 'Unknown',
      price: json['price'] ?? 'N/A',
      url: json['product_url'] ?? '',
      cleanIngreds: json['clean_ingreds'],
    );
  }
}
