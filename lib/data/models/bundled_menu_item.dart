import '../../domain/models/menu_item.dart';

abstract final class BundledMenuItem {
  static final _idPattern = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
  static final _imagePattern = RegExp(r'^assets/images/[a-z0-9-]+\.webp$');

  static MenuItem parse(Object? entry) {
    if (entry is! Map<String, Object?>) {
      throw const FormatException('Menu item must be a JSON object.');
    }

    final id = _readString(entry, 'id');
    final name = _readString(entry, 'name');
    final category = switch (entry['category']) {
      'roll' => MenuCategory.roll,
      'street' => MenuCategory.streetFood,
      'set' => MenuCategory.set,
      _ => throw FormatException('Unknown category for menu item $id.'),
    };
    final priceAmd = entry['priceAmd'];
    final imageAsset = _readString(entry, 'imageAsset');
    final sourceUrl = Uri.tryParse(_readString(entry, 'sourceUrl'));

    if (!_idPattern.hasMatch(id)) {
      throw FormatException('Invalid menu item ID: $id.');
    }
    if (priceAmd is! int || priceAmd <= 0) {
      throw FormatException('Invalid AMD price for menu item $id.');
    }
    if (!_imagePattern.hasMatch(imageAsset)) {
      throw FormatException('Invalid photo asset for menu item $id.');
    }
    if (sourceUrl == null ||
        sourceUrl.scheme != 'https' ||
        sourceUrl.host.isEmpty) {
      throw FormatException('Invalid source URL for menu item $id.');
    }

    return MenuItem(
      id: id,
      name: name,
      category: category,
      priceAmd: priceAmd,
      imageAsset: imageAsset,
      sourceUrl: sourceUrl,
    );
  }

  static String _readString(Map<String, Object?> item, String key) {
    final value = item[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Expected a nonempty menu field: $key.');
    }
    return value;
  }
}
