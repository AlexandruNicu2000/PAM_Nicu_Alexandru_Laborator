import 'package:equatable/equatable.dart';

class ProductColorEntity extends Equatable {
  final String id;
  final String name;
  final String hexValue;

  const ProductColorEntity({
    required this.id,
    required this.name,
    required this.hexValue,
  });

  @override
  List<Object?> get props => [id, name, hexValue];
}

class ReviewEntity extends Equatable {
  final String id;
  final String author;
  final String avatarUrl;
  final double rating;
  final String createdAtLabel;
  final String text;

  const ReviewEntity({
    required this.id,
    required this.author,
    required this.avatarUrl,
    required this.rating,
    required this.createdAtLabel,
    required this.text,
  });

  @override
  List<Object?> get props => [id, author, avatarUrl, rating, createdAtLabel, text];
}

class RatingBreakdownEntity extends Equatable {
  final int stars;
  final int percentage;

  const RatingBreakdownEntity({required this.stars, required this.percentage});

  @override
  List<Object?> get props => [stars, percentage];
}

class Product extends Equatable {
  final String id;
  final String name;
  final double price;
  final String currency;
  final String imageUrl;
  final String category;
  final bool isFavorite;
  final List<String> galleryImageUrls;
  final double rating;
  final int ratingCount;
  final int reviewCount;
  final String description;
  final List<ProductColorEntity> availableColors;
  final List<String> availableSizes;
  final Map<String, bool> sizeAvailability;
  final List<RatingBreakdownEntity> ratingBreakdown;
  final List<ReviewEntity> reviews;
  final List<Product> similarProducts;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.imageUrl,
    this.category = 'Women',
    this.isFavorite = false,
    this.galleryImageUrls = const [],
    this.rating = 4.8,
    this.ratingCount = 0,
    this.reviewCount = 0,
    this.description = '',
    this.availableColors = const [],
    this.availableSizes = const ['S', 'M', 'L'],
    this.sizeAvailability = const {'S': true, 'M': true, 'L': true},
    this.ratingBreakdown = const [],
    this.reviews = const [],
    this.similarProducts = const [],
  });

  Product copyWith({bool? isFavorite}) {
    return Product(
      id: id,
      name: name,
      price: price,
      currency: currency,
      imageUrl: imageUrl,
      category: category,
      isFavorite: isFavorite ?? this.isFavorite,
      galleryImageUrls: galleryImageUrls,
      rating: rating,
      ratingCount: ratingCount,
      reviewCount: reviewCount,
      description: description,
      availableColors: availableColors,
      availableSizes: availableSizes,
      sizeAvailability: sizeAvailability,
      ratingBreakdown: ratingBreakdown,
      reviews: reviews,
      similarProducts: similarProducts,
    );
  }

  @override
  List<Object?> get props => [id, name, price, currency, imageUrl, category, isFavorite];
}

class FeedData extends Equatable {
  final String storeName;
  final List<Product> featureProducts;
  final List<Product> recommendedProducts;

  const FeedData({
    required this.storeName,
    required this.featureProducts,
    required this.recommendedProducts,
  });

  List<Product> get allProducts => [...featureProducts, ...recommendedProducts];

  @override
  List<Object?> get props => [storeName, featureProducts, recommendedProducts];
}