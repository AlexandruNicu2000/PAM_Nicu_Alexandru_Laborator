import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';
import '../../core/error/exceptions.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<Map<String, dynamic>> fetchRawFeed();
  Future<ProductModel> fetchProductDetails();
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final http.Client client;

  ProductRemoteDataSourceImpl({required this.client});

  @override
  Future<Map<String, dynamic>> fetchRawFeed() async {
    try {
      final response = await client
          .get(
        Uri.parse(ApiConstants.feedEndpoint),
        headers: {'Content-Type': 'application/json'},
      )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw ServerException('Eroare server: cod ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Nu s-a putut conecta la server: $e');
    }
  }

  @override
  Future<ProductModel> fetchProductDetails() async {
    try {
      final response = await client
          .get(
        Uri.parse(ApiConstants.feedDetailsEndpoint),
        headers: {'Content-Type': 'application/json'},
      )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        final productMap = (decoded['productPage']?['product'] ??
            decoded['product'] ??
            decoded) as Map<String, dynamic>;
        return ProductModel.fromJson(productMap);
      } else {
        throw ServerException('Eroare detalii produs: cod ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Nu s-au putut încărca detaliile: $e');
    }
  }
}