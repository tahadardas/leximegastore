import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/features/categories/data/models/category_model.dart';
import 'package:lexi_mega_store/features/categories/domain/entities/categories_strip_payload.dart';

void main() {
  group('CategoryModel.fromJson', () {
    test('uses categories page order before other order fields', () {
      final model = CategoryModel.fromJson({
        'id': 11,
        'name': 'Bags',
        'sort_order': 99,
        'admin_order_index': 12,
        'categories_page_order_index': 0,
      });

      expect(model.sortOrder, 0);
    });

    test('uses WordPress admin order index before legacy sort_order', () {
      final model = CategoryModel.fromJson({
        'id': 12,
        'name': 'Bags',
        'sort_order': 99,
        'admin_order_index': 3,
      });

      expect(model.sortOrder, 3);
    });

    test('uses generic order index when admin order index is missing', () {
      final model = CategoryModel.fromJson({
        'id': 14,
        'name': 'Bags',
        'sort_order': 99,
        'order_index': 4,
      });

      expect(model.sortOrder, 4);
    });

    test(
      'falls back to legacy sort_order when admin order index is missing',
      () {
        final model = CategoryModel.fromJson({
          'id': 13,
          'name': 'School',
          'sort_order': 7,
        });

        expect(model.sortOrder, 7);
      },
    );

    test('parses WooCommerce Store API category payloads', () {
      final model = CategoryModel.fromJson({
        'id': 795,
        'name': 'أقلام تأشير',
        'slug': 'highlighters',
        'parent': 791,
        'count': 27,
        'image': {'src': 'https://example.com/category.jpg'},
      });

      expect(model.id, 795);
      expect(model.name, 'أقلام تأشير');
      expect(model.parentId, 791);
      expect(model.count, 27);
      expect(model.image, 'https://example.com/category.jpg');
    });
  });

  group('CategoriesStripPayload.fromJson', () {
    test('parses payload correctly with all settings and items', () {
      final payload = CategoriesStripPayload.fromJson({
        'settings': {
          'enabled': true,
          'auto_scroll_enabled': false,
          'max_visible_items': 20,
          'title_color': 'FF111827',
          'circle_background_color': 'FFF8FAFC',
          'background_color': 'FFFFFFFF',
          'accent_color': 'FFFFC107',
          'text_color': 'FF111827',
          'title_ar': 'تسوق حسب التصنيف',
          'card_background_color': 'FFFFFFFF',
          'card_border_color': 'FFE5E7EB',
        },
        'items': [
          {
            'id': 12,
            'name': 'Bags',
            'display_name': 'حقائب',
            'slug': 'bags',
            'parent_id': 0,
            'parent': 0,
            'depth': 0,
            'count': 5,
            'image_url': 'https://example.com/bag.jpg',
            'image': 'https://example.com/bag.jpg',
            'visible_in_home_strip': true,
            'sort_order': 10,
            'strip_sort_order': 10,
            'strip_label_ar': 'حقائب',
            'strip_icon_url': 'https://example.com/icon.png',
            'strip_background_color': 'FFFFFFFF',
            'strip_card_background_color': 'FFFFFFFF',
            'strip_border_color': 'FFE5E7EB',
            'strip_circle_background_color': 'FFF8FAFC',
            'strip_accent_color': 'FFFFC107',
            'strip_text_color': 'FF111827',
          },
        ],
        'version': '1',
      });

      expect(payload.version, '1');
      expect(payload.settings.enabled, true);
      expect(payload.settings.autoScrollEnabled, false);
      expect(payload.settings.titleAr, 'تسوق حسب التصنيف');
      expect(payload.items.length, 1);
      expect(payload.items[0].id, 12);
      expect(payload.items[0].name, 'Bags');
      expect(payload.items[0].parentId, 0);
      expect(payload.items[0].count, 5);
      expect(payload.items[0].image, 'https://example.com/bag.jpg');
    });
  });
}
