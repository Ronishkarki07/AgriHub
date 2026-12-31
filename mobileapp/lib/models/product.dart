class Product {
  final int id;
  final String name;
  final String category;
  final String unit;
  final double price;
  final int stock;

  Product.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      name = json['name'],
      category = json['category'],
      unit = json['unit'],
      price = (json['price'] as num).toDouble(),
      stock = json['stock'];
}
