import 'package:hive_flutter/hive_flutter.dart';

/// Initialise Hive et expose les noms de "box" utilisées pour le cache
/// local (mode hors-ligne) et les favoris.
class HiveService {
  const HiveService._();

  static const String productsBox = 'products_box';
  static const String favoritesBox = 'favorites_box';
  static const String metaBox = 'meta_box'; // ex: timestamp du dernier sync

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<Map<dynamic, dynamic>>(productsBox);
    await Hive.openBox<String>(favoritesBox);
    await Hive.openBox<dynamic>(metaBox);
  }
}
