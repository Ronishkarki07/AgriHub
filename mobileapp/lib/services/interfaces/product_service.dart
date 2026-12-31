import 'package:mobileapp/models/product.dart';

abstract interface class ProductService {
  Future<List<Product>> myProducts();

  Future<Product> publishProduct({
    required String name,
    required String category,
    required String unit,
    required double price,
    required int stock,
  });

  Future<Product> updateProduct(
    int id, {
    required double price,
    required int stock,
  });
}
