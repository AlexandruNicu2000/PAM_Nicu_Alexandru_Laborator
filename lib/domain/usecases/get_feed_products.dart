import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetFeedProducts {
  final ProductRepository repository;

  GetFeedProducts(this.repository);

  Future<FeedData> call() async {
    return await repository.getFeed();
  }
}