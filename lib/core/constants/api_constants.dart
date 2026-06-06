/// Centralised API endpoint configuration.
///
/// Keeping the base URL here means the Data layer is the *only* place that
/// knows about the network. The Presentation layer never references these.
class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';

  static String products({int limit = 100, int skip = 0}) =>
      '$baseUrl/products?limit=$limit&skip=$skip';

  static String productById(int id) => '$baseUrl/products/$id';

  static String search(String query) =>
      '$baseUrl/products/search?q=${Uri.encodeQueryComponent(query)}';
}
