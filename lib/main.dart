import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'data/datasources/product_remote_datasource.dart';
import 'data/repositories/product_repository_impl.dart';
import 'domain/usecases/get_feed_products.dart';
import 'domain/usecases/get_product_details.dart';
import 'presentation/cubit/feed_cubit.dart';
import 'presentation/screens/home_screen.dart';

void main() {
  final httpClient = http.Client();
  final remoteDataSource = ProductRemoteDataSourceImpl(client: httpClient);
  final productRepository = ProductRepositoryImpl(remoteDataSource: remoteDataSource);

  final getFeedProducts = GetFeedProducts(productRepository);
  final getProductDetails = GetProductDetails(productRepository);

  runApp(
    MyApp(
      getFeedProducts: getFeedProducts,
      getProductDetails: getProductDetails,
    ),
  );
}

class MyApp extends StatelessWidget {
  final GetFeedProducts getFeedProducts;
  final GetProductDetails getProductDetails;

  const MyApp({
    Key? key,
    required this.getFeedProducts,
    required this.getProductDetails,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<GetProductDetails>.value(
      value: getProductDetails,
      child: BlocProvider<FeedCubit>(
        create: (_) => FeedCubit(getFeedProducts: getFeedProducts)..loadFeed(),
        child: MaterialApp(
          title: 'GemStore - Lab 4',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: Colors.white,
          ),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}