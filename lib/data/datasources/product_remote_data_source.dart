import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/api_constants.dart';
import '../../core/error/exceptions.dart';
import '../models/product_model.dart';

/// Talks to the dummyjson REST API. This is the ONLY type in the codebase that
/// performs network I/O for products.
abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts();
  Future<ProductModel> getProductById(int id);
  Future<List<ProductModel>> searchProducts(String query);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final http.Client client;

  const ProductRemoteDataSourceImpl({required this.client});

  @override
  Future<List<ProductModel>> getProducts() async {
    final uri = Uri.parse(ApiConstants.products(limit: 100));
    return _fetchList(uri);
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    final uri = Uri.parse(ApiConstants.search(query));
    return _fetchList(uri);
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    final uri = Uri.parse(ApiConstants.productById(id));
    try {
      final response = await client.get(uri);
      if (response.statusCode == 200) {
        final map = json.decode(response.body) as Map<String, dynamic>;
        return ProductModel.fromJson(map);
      }
      throw ServerException(
        'Failed to load product $id (HTTP ${response.statusCode})',
      );
    } on FormatException catch (e) {
      throw ServerException('Malformed response: ${e.message}');
    }
  }

  Future<List<ProductModel>> _fetchList(Uri uri) async {
    try {
      final response = await client.get(uri);
      if (response.statusCode == 200) {
        final map = json.decode(response.body) as Map<String, dynamic>;
        final products = (map['products'] as List<dynamic>? ?? const []);
        return products
            .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw ServerException(
        'Failed to load products (HTTP ${response.statusCode})',
      );
    } on FormatException catch (e) {
      throw ServerException('Malformed response: ${e.message}');
    }
  }
}
