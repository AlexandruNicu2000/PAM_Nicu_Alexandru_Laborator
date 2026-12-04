import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_feed_products.dart';
import 'feed_state.dart';

class FeedCubit extends Cubit<FeedState> {
  final GetFeedProducts getFeedProducts;

  String _storeName = 'GemStore';
  List<Product> _allProducts = [];
  List<Product> _recommendedProducts = [];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _onlyFavorites = false;
  String? _sortCriteria;

  FeedCubit({required this.getFeedProducts}) : super(FeedLoading());

  Future<void> loadFeed() async {
    emit(FeedLoading());
    try {
      final feedData = await getFeedProducts();
      _storeName = feedData.storeName;
      _allProducts = feedData.allProducts;
      _recommendedProducts = feedData.recommendedProducts;

      if (_allProducts.isEmpty) {
        emit(const FeedEmpty());
      } else {
        _applyFilters();
      }
    } catch (e) {
      emit(FeedError(e.toString()));
    }
  }

  void searchProducts(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void filterByCategory(String category) {
    _selectedCategory = (_selectedCategory == category) ? 'All' : category;
    _applyFilters();
  }

  void toggleFavoritesFilter() {
    _onlyFavorites = !_onlyFavorites;
    _applyFilters();
  }

  void sortProducts(String criteria) {
    _sortCriteria = criteria;
    _applyFilters();
  }

  void toggleFavorite(String productId) {
    _allProducts = _allProducts
        .map((p) => p.id == productId ? p.copyWith(isFavorite: !p.isFavorite) : p)
        .toList();
    _applyFilters();
  }

  void _applyFilters() {
    List<Product> result = List<Product>.from(_allProducts);

    if (_selectedCategory != 'All') {
      result = result
          .where((p) => p.category.toLowerCase() == _selectedCategory.toLowerCase())
          .toList();
    }

    if (_onlyFavorites) {
      result = result.where((p) => p.isFavorite).toList();
    }

    if (_searchQuery.isNotEmpty) {
      result = result
          .where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    if (_sortCriteria == 'price_asc') {
      result.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sortCriteria == 'price_desc') {
      result.sort((a, b) => b.price.compareTo(a.price));
    } else if (_sortCriteria == 'name_asc') {
      result.sort((a, b) => a.name.compareTo(b.name));
    }

    if (result.isEmpty) {
      emit(FeedEmpty(selectedCategory: _selectedCategory));
    } else {
      emit(FeedSuccess(
        storeName: _storeName,
        allProducts: _allProducts,
        displayedProducts: result,
        recommendedProducts: _recommendedProducts,
        selectedCategory: _selectedCategory,
        searchQuery: _searchQuery,
        onlyFavorites: _onlyFavorites,
      ));
    }
  }
}