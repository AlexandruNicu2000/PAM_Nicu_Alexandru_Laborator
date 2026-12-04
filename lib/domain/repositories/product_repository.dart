import '../entities/product.dart';

abstract class ProductRepository {
  Future<FeedData> getFeed();
  Future<Product> getProductDetails(Product fallbackProduct);
}