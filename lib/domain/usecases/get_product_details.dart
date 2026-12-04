import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProductDetails {
  final ProductRepository repository;

  GetProductDetails(this.repository);

  Future<Product> call(Product fallbackProduct) async {
    return await repository.getProductDetails(fallbackProduct);
  }
}