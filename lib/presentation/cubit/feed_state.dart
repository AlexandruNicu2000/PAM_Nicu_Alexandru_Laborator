import 'package:equatable/equatable.dart';
import '../../domain/entities/product.dart';

abstract class FeedState extends Equatable {
  const FeedState();

  @override
  List<Object?> get props => [];
}

class FeedLoading extends FeedState {}

class FeedError extends FeedState {
  final String message;
  const FeedError(this.message);

  @override
  List<Object?> get props => [message];
}

class FeedEmpty extends FeedState {
  final String selectedCategory;
  const FeedEmpty({this.selectedCategory = 'All'});

  @override
  List<Object?> get props => [selectedCategory];
}

class FeedSuccess extends FeedState {
  final String storeName;
  final List<Product> allProducts;
  final List<Product> displayedProducts;
  final List<Product> recommendedProducts;
  final String selectedCategory;
  final String searchQuery;
  final bool onlyFavorites;

  const FeedSuccess({
    required this.storeName,
    required this.allProducts,
    required this.displayedProducts,
    required this.recommendedProducts,
    this.selectedCategory = 'All',
    this.searchQuery = '',
    this.onlyFavorites = false,
  });

  @override
  List<Object?> get props => [
    storeName,
    allProducts,
    displayedProducts,
    recommendedProducts,
    selectedCategory,
    searchQuery,
    onlyFavorites,
  ];
}