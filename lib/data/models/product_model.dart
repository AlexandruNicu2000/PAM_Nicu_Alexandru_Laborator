import '../../domain/entities/product.dart';

class ProductColorModel extends ProductColorEntity {
  const ProductColorModel({
    required super.id,
    required super.name,
    required super.hexValue,
  });

  factory ProductColorModel.fromJson(Map<String, dynamic> json) {
    return ProductColorModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      hexValue: json['value']?.toString() ?? '#000000',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'value': hexValue,
  };
}

class ReviewModel extends ReviewEntity {
  const ReviewModel({
    required super.id,
    required super.author,
    required super.avatarUrl,
    required super.rating,
    required super.createdAtLabel,
    required super.text,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id']?.toString() ?? '',
      author: json['author']?.toString() ?? 'Anonymous',
      avatarUrl: json['avatarUrl']?.toString() ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      createdAtLabel: json['createdAtLabel']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'author': author,
    'avatarUrl': avatarUrl,
    'rating': rating,
    'createdAtLabel': createdAtLabel,
    'text': text,
  };
}

class RatingBreakdownModel extends RatingBreakdownEntity {
  const RatingBreakdownModel({required super.stars, required super.percentage});

  factory RatingBreakdownModel.fromJson(Map<String, dynamic> json) {
    return RatingBreakdownModel(
      stars: (json['stars'] as num?)?.toInt() ?? 5,
      percentage: (json['percentage'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'stars': stars,
    'percentage': percentage,
  };
}

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.price,
    required super.currency,
    required super.imageUrl,
    super.category,
    super.isFavorite,
    super.galleryImageUrls,
    super.rating,
    super.ratingCount,
    super.reviewCount,
    super.description,
    super.availableColors,
    super.availableSizes,
    super.sizeAvailability,
    super.ratingBreakdown,
    super.reviews,
    super.similarProducts,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json, {String defaultCategory = 'Women'}) {
    final actions = json['actions'] as Map<String, dynamic>?;

    return ProductModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['title']?.toString() ?? 'Product',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency']?.toString() ?? 'USD',
      imageUrl: json['mainImageUrl']?.toString() ?? json['imageUrl']?.toString() ?? '',
      category: json['category']?.toString() ?? defaultCategory,
      isFavorite: actions?['isFavorite'] as bool? ?? json['isFavorite'] as bool? ?? false,
      galleryImageUrls: json['galleryImageUrls'] != null
          ? List<String>.from(json['galleryImageUrls'])
          : const [],
      rating: (json['rating'] as num?)?.toDouble() ?? 4.9,
      ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 83,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 47,
      description: json['description']?.toString() ?? '',
      availableColors: json['availableColors'] != null
          ? (json['availableColors'] as List)
          .map((e) => ProductColorModel.fromJson(e as Map<String, dynamic>))
          .toList()
          : const [],
      availableSizes: json['availableSizes'] != null
          ? List<String>.from(json['availableSizes'])
          : const ['S', 'M', 'L'],
      sizeAvailability: json['sizeAvailability'] != null
          ? Map<String, bool>.from(json['sizeAvailability'])
          : const {'S': true, 'M': true, 'L': true},
      ratingBreakdown: json['ratingBreakdown'] != null
          ? (json['ratingBreakdown'] as List)
          .map((e) => RatingBreakdownModel.fromJson(e as Map<String, dynamic>))
          .toList()
          : const [],
      reviews: json['reviews'] != null
          ? (json['reviews'] as List)
          .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
          .toList()
          : const [],
      similarProducts: json['similarProducts'] != null
          ? (json['similarProducts'] as List)
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList()
          : const [],
    );
  }

  // SERIALIZARE (Obiect Dart -> JSON)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'currency': currency,
      'imageUrl': imageUrl,
      'category': category,
      'isFavorite': isFavorite,
      'rating': rating,
      'ratingCount': ratingCount,
      'reviewCount': reviewCount,
      'description': description,
      'availableSizes': availableSizes,
      'sizeAvailability': sizeAvailability,
    };
  }
}