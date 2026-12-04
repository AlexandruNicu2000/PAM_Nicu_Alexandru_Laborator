import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/feed_cubit.dart';
import '../cubit/feed_state.dart';
import '../widgets/category_item.dart';
import '../widgets/product_card.dart';
import '../widgets/section_header.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: _isSearching
            ? IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () {
            setState(() {
              _isSearching = false;
              _searchController.clear();
            });
            context.read<FeedCubit>().searchProducts('');
          },
        )
            : IconButton(
          icon: const Icon(Icons.menu, color: Colors.black),
          onPressed: () {},
        ),
        title: _isSearching
            ? TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search products...',
            border: InputBorder.none,
          ),
          onChanged: (value) => context.read<FeedCubit>().searchProducts(value),
        )
            : const Text(
          'GemStore',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: !_isSearching,
        actions: [
          if (!_isSearching)
            IconButton(
              icon: const Icon(Icons.search, color: Colors.black),
              onPressed: () => setState(() => _isSearching = true),
            ),
          IconButton(
            icon: const Icon(Icons.favorite_border, color: Colors.black),
            tooltip: 'Filtrează favorite',
            onPressed: () => context.read<FeedCubit>().toggleFavoritesFilter(),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort, color: Colors.black),
            onSelected: (criteria) => context.read<FeedCubit>().sortProducts(criteria),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'price_asc', child: Text('Price: Low to High')),
              PopupMenuItem(value: 'price_desc', child: Text('Price: High to Low')),
              PopupMenuItem(value: 'name_asc', child: Text('Name: A - Z')),
            ],
          ),
        ],
      ),
      body: BlocBuilder<FeedCubit, FeedState>(
        builder: (context, state) {
          if (state is FeedLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.black),
                  SizedBox(height: 12),
                  Text('Se încarcă datele din API...', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          if (state is FeedError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off, size: 48, color: Colors.redAccent),
                    const SizedBox(height: 12),
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<FeedCubit>().loadFeed(),
                      child: const Text('Reîncearcă'),
                    ),
                  ],
                ),
              ),
            );
          }

          final selectedCategory = state is FeedSuccess
              ? state.selectedCategory
              : (state is FeedEmpty ? state.selectedCategory : 'All');

          return RefreshIndicator(
            onRefresh: () => context.read<FeedCubit>().loadFeed(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  // 1. CATEGORII
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      CategoryItem(
                        icon: Icons.female,
                        label: 'Women',
                        isSelected: selectedCategory == 'Women',
                        onTap: () => context.read<FeedCubit>().filterByCategory('Women'),
                      ),
                      CategoryItem(
                        icon: Icons.male,
                        label: 'Men',
                        isSelected: selectedCategory == 'Men',
                        onTap: () => context.read<FeedCubit>().filterByCategory('Men'),
                      ),
                      CategoryItem(
                        icon: Icons.watch,
                        label: 'Accessories',
                        isSelected: selectedCategory == 'Accessories',
                        onTap: () => context.read<FeedCubit>().filterByCategory('Accessories'),
                      ),
                      CategoryItem(
                        icon: Icons.face,
                        label: 'Beauty',
                        isSelected: selectedCategory == 'Beauty',
                        onTap: () => context.read<FeedCubit>().filterByCategory('Beauty'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 2. HERO BANNER
                  Container(
                    height: 160,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3ECE7),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Padding(
                            padding: EdgeInsets.all(20.0),
                            child: Text(
                              'Autumn\nCollection\n2021',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, height: 1.2),
                            ),
                          ),
                        ),
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(16),
                            bottomRight: Radius.circular(16),
                          ),
                          child: SizedBox(
                            width: 140,
                            height: 160,
                            child: Image.network(
                              'https://images.unsplash.com/photo-1529139574466-a303027c1d8b?auto=format&fit=crop&w=600&q=80',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 3. FEATURE PRODUCTS DIN REST API
                  SectionHeader(
                    title: 'Feature Products',
                    onShowAll: () => context.read<FeedCubit>().searchProducts(''),
                  ),
                  const SizedBox(height: 12),

                  if (state is FeedEmpty)
                    const SizedBox(
                      height: 180,
                      child: Center(
                        child: Text('Nu există produse pentru filtrul selectat.'),
                      ),
                    )
                  else if (state is FeedSuccess)
                    SizedBox(
                      height: 235,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: state.displayedProducts.length,
                        itemBuilder: (context, index) {
                          final product = state.displayedProducts[index];
                          return ProductCard(
                            product: product,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(product: product),
                                ),
                              );
                            },
                            onFavoriteToggle: () {
                              context.read<FeedCubit>().toggleFavorite(product.id);
                            },
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 24),

                  // 4. RECOMMENDED DIN REST API
                  if (state is FeedSuccess && state.recommendedProducts.isNotEmpty) ...[
                    SectionHeader(
                      title: 'Recommended',
                      onShowAll: () {},
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: state.recommendedProducts.length,
                        itemBuilder: (context, index) {
                          final item = state.recommendedProducts[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(product: item),
                                ),
                              );
                            },
                            child: Container(
                              width: 220,
                              margin: const EdgeInsets.only(right: 16),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8F8F8),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      item.imageUrl,
                                      width: 58,
                                      height: 58,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          item.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '\$ ${item.price.toStringAsFixed(2)}',
                                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 30),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}