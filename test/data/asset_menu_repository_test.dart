import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imperia_sushi/data/repositories/asset_menu_repository.dart';
import 'package:imperia_sushi/domain/models/menu_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'loads the 16 published prices and decodes each bundled photo',
    () async {
      final repository = AssetMenuRepository(bundle: rootBundle);
      final items = await repository.loadMenu();
      const published = {
        'tataki-syake': ('Tataki Syake', 3500, 'DfZzFeuNYgj'),
        'kani-burger': ('Kani Burger', 2900, 'DdeSQE4DXTL'),
        'ebi-roll-dog': ('Ebi Roll-Dog', 3500, 'Dbh5onUjX-P'),
        'luxe-9': ('Luxe 9', 15900, 'DFNiDS8M8KS'),
        'luxe-34': ('Luxe 34', 12900, 'Dda6cHojRaA'),
        'luxe-27': ('Luxe 27', 18900, 'DSA6YTPjVHd'),
        'luxe-36': ('Luxe 36', 16900, 'DdoRcM_DcQy'),
        'luxe-39': ('Luxe 39', 17900, 'DeSXPrpjTrw'),
        'luxe-38': ('Luxe 38', 13900, 'DeJPK5djY20'),
        'luxe-37': ('Luxe 37', 13900, 'Dd8b6whjVlr'),
        'luxe-35': ('Luxe 35', 14900, 'DdkD0zkjete'),
        'luxe-12': ('Luxe 12', 22500, 'DHlhJcTs5YW'),
        'luxe-18': ('Luxe 18', 19900, 'DKEV8UiMiSv'),
        'luxe-25': ('Luxe 25', 19900, 'DPMBvRfDWTA'),
        'luxe-33': ('Luxe 33', 19900, 'DZLXizUDYIs'),
        'luxe-32': ('Luxe 32', 18900, 'DYW50GEDVq5'),
      };

      expect(items.map((item) => item.id), unorderedEquals(published.keys));
      expect(
        items.where((item) => item.category == MenuCategory.roll),
        hasLength(1),
      );
      expect(
        items.where((item) => item.category == MenuCategory.streetFood),
        hasLength(2),
      );
      expect(
        items.where((item) => item.category == MenuCategory.set),
        hasLength(13),
      );

      for (final item in items) {
        final (name, price, post) = published[item.id]!;
        expect(item.name, name);
        expect(item.priceAmd, price);
        expect(
          item.sourceUrl,
          Uri.parse('https://www.instagram.com/imperia_.sushi/p/$post/'),
        );
        expect(item.imageAsset, 'assets/images/${item.id}.webp');
        final bytes = await rootBundle.load(item.imageAsset);
        final codec = await ui.instantiateImageCodec(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          targetWidth: 48,
        );
        try {
          final frame = await codec.getNextFrame();
          try {
            expect(frame.image.height, greaterThan(0), reason: item.id);
          } finally {
            frame.image.dispose();
          }
        } finally {
          codec.dispose();
        }
      }
    },
  );

  test('rejects duplicate IDs in the bundled list', () async {
    final repository = AssetMenuRepository(
      bundle: _CatalogBundle([_item, _item]),
    );

    await expectLater(
      repository.loadMenu(),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('Duplicate menu item ID: tataki-syake'),
        ),
      ),
    );
  });

  test('rejects a fractional AMD price', () async {
    final repository = AssetMenuRepository(
      bundle: _CatalogBundle([
        {..._item, 'priceAmd': 3500.50},
      ]),
    );

    await expectLater(repository.loadMenu(), throwsFormatException);
  });
}

const _item = {
  'id': 'tataki-syake',
  'name': 'Tataki Syake',
  'category': 'roll',
  'priceAmd': 3500,
  'imageAsset': 'assets/images/tataki-syake.webp',
  'sourceUrl': 'https://www.instagram.com/imperia_.sushi/p/DfZzFeuNYgj/',
};

class _CatalogBundle extends CachingAssetBundle {
  _CatalogBundle(this.catalog);

  final List<Map<String, Object>> catalog;

  @override
  Future<ByteData> load(String key) async {
    return ByteData.sublistView(
      Uint8List.fromList(utf8.encode(jsonEncode(catalog))),
    );
  }
}
