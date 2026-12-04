import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_product_details.dart';
import '../cubit/detail_cubit.dart';
import '../cubit/detail_state.dart';
import '../cubit/feed_cubit.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({Key? key, required this.product}) : super(key: key);

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int selectedColorIndex = 0;
  String selectedSize = 'L';
  late bool isFavorite;

  @override
  void initState() {
    super.initState();
    isFavorite = widget.product.isFavorite;
  }

  Color _parseHex(String hex) {
    final clean = hex.replaceAll('#', '');
    return Color(int.parse(clean.length == 6 ? 'FF$clean' : clean, radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => DetailCubit(
        getProductDetails: ctx.read<GetProductDetails>(),
      )..loadDetails(widget.product),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: BlocBuilder<DetailCubit, DetailState>(
          builder: (context, state) {
            if (state is DetailLoading) {
              return const Center(child: CircularProgressIndicator(color: Colors.black));
            }

            if (state is DetailError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.message),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.read<DetailCubit>().loadDetails(widget.product),
                      child: const Text('Reîncearcă'),
                    ),
                  ],
                ),
              );
            }

            final product = (state as DetailLoaded).product;
            final images = product.galleryImageUrls.isNotEmpty
                ? product.galleryImageUrls
                : [product.imageUrl];

            return Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      // GALERIE IMAGINI
                      Container(
                        height: 400,
                        width: double.infinity,
                        color: const Color(0xFFF6F6F6),
                        child: PageView.builder(
                          itemCount: images.length,
                          itemBuilder: (_, index) => Image.network(
                            images[index],
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                            const Icon(Icons.checkroom, size: 100, color: Colors.grey),
                          ),
                        ),
                      ),

                      // CONȚINUT DETALII
                      Container(
                        transform: Matrix4.translationValues(0, -20, 0),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    product.name,
                                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Text(
                                  '\$ ${product.price.toStringAsFixed(2)}',
                                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // RATING
                            Row(
                              children: [
                                ...List.generate(
                                  5,
                                      (index) => Icon(
                                    Icons.star,
                                    size: 18,
                                    color: index < product.rating.floor()
                                        ? const Color(0xFF5A756C)
                                        : Colors.grey[300],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${product.rating} (${product.reviewCount} reviews)',
                                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // CULORI ȘI MĂRIMI DIN API
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Color', style: TextStyle(color: Colors.grey, fontSize: 13)),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: List.generate(
                                        product.availableColors.length,
                                            (index) => GestureDetector(
                                          onTap: () => setState(() => selectedColorIndex = index),
                                          child: Container(
                                            margin: const EdgeInsets.only(right: 12),
                                            padding: const EdgeInsets.all(2),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: selectedColorIndex == index
                                                    ? Colors.black
                                                    : Colors.transparent,
                                                width: 1.5,
                                              ),
                                            ),
                                            child: CircleAvatar(
                                              radius: 12,
                                              backgroundColor: _parseHex(product.availableColors[index].hexValue),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Size', style: TextStyle(color: Colors.grey, fontSize: 13)),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: product.availableSizes.map((size) {
                                        final isSelected = selectedSize == size;
                                        return GestureDetector(
                                          onTap: () => setState(() => selectedSize = size),
                                          child: Container(
                                            margin: const EdgeInsets.only(left: 8),
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: isSelected
                                                  ? const Color(0xFF4A4A4A)
                                                  : const Color(0xFFF5F5F5),
                                            ),
                                            child: Center(
                                              child: Text(
                                                size,
                                                style: TextStyle(
                                                  color: isSelected ? Colors.white : Colors.black,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            const Divider(),

                            // DESCRIERE
                            ExpansionTile(
                              title: const Text(
                                'Description',
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 16),
                              ),
                              tilePadding: EdgeInsets.zero,
                              initiallyExpanded: true,
                              children: [
                                Text(
                                  product.description,
                                  style: const TextStyle(color: Colors.grey, height: 1.5, fontSize: 13),
                                ),
                              ],
                            ),
                            const Divider(),

                            // RECENZII DIN API
                            if (product.reviews.isNotEmpty)
                              ExpansionTile(
                                title: Text(
                                  'Reviews (${product.reviewCount})',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 16),
                                ),
                                tilePadding: EdgeInsets.zero,
                                initiallyExpanded: true,
                                children: product.reviews.map((rev) {
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: CircleAvatar(
                                      backgroundImage: NetworkImage(rev.avatarUrl),
                                    ),
                                    title: Text(rev.author, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                    subtitle: Text(rev.text, style: const TextStyle(fontSize: 12)),
                                    trailing: Text(rev.createdAtLabel, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                  );
                                }).toList(),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // BUTOANE SUS (Înapoi + Favorite)
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          child: IconButton(
                            icon: Icon(
                              isFavorite ? Icons.favorite : Icons.favorite_border,
                              color: isFavorite ? Colors.red : Colors.black,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() => isFavorite = !isFavorite);
                              context.read<FeedCubit>().toggleFavorite(product.id);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        bottomNavigationBar: Container(
          height: 75,
          decoration: const BoxDecoration(
            color: Color(0xFF343434),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${widget.product.name} a fost adăugat în coș!')),
              );
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 22),
                SizedBox(width: 10),
                Text(
                  'Add To Cart',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}