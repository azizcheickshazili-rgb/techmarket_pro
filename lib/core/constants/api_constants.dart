/// Centralise toutes les constantes liées à l'API.
///
/// On utilise DummyJSON (https://dummyjson.com) : une API REST publique
/// et réelle qui fournit une authentification JWT complète (login, refresh
/// token) ainsi qu'un catalogue de produits — adapté au thème e-commerce
/// de TechMarket.
class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';

  // Auth
  static const String login = '/auth/login';
  static const String refreshToken = '/auth/refresh';
  static const String me = '/auth/me';
  static const String register = '/users/add';

  // Products
  static const String products = '/products';
  static const String productDetail = '/products/'; // + id
  static const String searchProducts = '/products/search';
  static const String categories = '/products/categories';

  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration receiveTimeout = Duration(seconds: 12);
}
