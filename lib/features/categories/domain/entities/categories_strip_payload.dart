import 'category_entity.dart';
import 'categories_strip_settings.dart';
import '../../data/models/category_model.dart';
import 'category_mapper.dart';

class CategoriesStripPayload {
  final CategoriesStripSettings settings;
  final List<CategoryEntity> items;
  final String version;

  const CategoriesStripPayload({
    required this.settings,
    required this.items,
    required this.version,
  });

  factory CategoriesStripPayload.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List? ?? [];
    final itemsList = rawItems
        .map((x) => CategoryModel.fromJson(Map<String, dynamic>.from(x as Map)))
        .map((m) => m.toEntity())
        .toList();

    return CategoriesStripPayload(
      settings: CategoriesStripSettings.fromJson(
        Map<String, dynamic>.from(json['settings'] as Map? ?? {}),
      ),
      items: itemsList,
      version: (json['version'] ?? '').toString(),
    );
  }
}
