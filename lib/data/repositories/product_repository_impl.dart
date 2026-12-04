import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;

  ProductRepositoryImpl({required this.remoteDataSource});

  @override
  Future<FeedData> getFeed() async {
    final rawJson = await remoteDataSource.fetchRawFeed();
    final homePage = (rawJson['homePage'] ?? rawJson) as Map<String, dynamic>;

    final storeName = homePage['storeName']?.toString() ?? 'GemStore';

    final featureJson = (homePage['featureProducts'] as List<dynamic>?) ?? [];
    final recommendedJson = (homePage['recommended'] as List<dynamic>?) ?? [];

    final featureProducts = featureJson
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>, defaultCategory: 'Women'))
        .toList();

    final recommendedProducts = recommendedJson
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>, defaultCategory: 'Men'))
        .toList();

    return FeedData(
      storeName: storeName,
      featureProducts: featureProducts,
      recommendedProducts: recommendedProducts,
    );
  }

  @override
  Future<Product> getProductDetails(Product fallbackProduct) async {
    final apiProduct = await remoteDataSource.fetchProductDetails();

    if (apiProduct.id == fallbackProduct.id) {
      return apiProduct.copyWith(isFavorite: fallbackProduct.isFavorite);
    }

    return Product(
      id: fallbackProduct.id,
      name: fallbackProduct.name,
      price: fallbackProduct.price,
      currency: fallbackProduct.currency,
      imageUrl: fallbackProduct.imageUrl,
      category: fallbackProduct.category,
      isFavorite: fallbackProduct.isFavorite,
      galleryImageUrls: [fallbackProduct.imageUrl, ...apiProduct.galleryImageUrls],
      rating: apiProduct.rating,
      ratingCount: apiProduct.ratingCount,
      reviewCount: apiProduct.reviewCount,
      description: fallbackProduct.description.isNotEmpty
          ? fallbackProduct.description
          : apiProduct.description,
      availableColors: apiProduct.availableColors,
      availableSizes: apiProduct.availableSizes,
      sizeAvailability: apiProduct.sizeAvailability,
      ratingBreakdown: apiProduct.ratingBreakdown,
      reviews: apiProduct.reviews,
      similarProducts: apiProduct.similarProducts,
    );
  }
}