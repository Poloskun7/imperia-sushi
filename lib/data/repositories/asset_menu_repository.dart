import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/models/menu_item.dart';
import '../../domain/repositories/menu_repository.dart';
import '../models/bundled_menu_item.dart';

class AssetMenuRepository implements MenuRepository {
  const AssetMenuRepository({required AssetBundle bundle}) : _bundle = bundle;

  final AssetBundle _bundle;

  @override
  Future<List<MenuItem>> loadMenu() async {
    final contents = await _bundle.loadString('assets/catalog/menu.json');
    final catalog = jsonDecode(contents);
    if (catalog is! List<Object?>) {
      throw const FormatException('Menu catalog must be a JSON array.');
    }

    final ids = <String>{};
    final items = <MenuItem>[];
    for (final entry in catalog) {
      final item = BundledMenuItem.parse(entry);
      if (!ids.add(item.id)) {
        throw FormatException('Duplicate menu item ID: ${item.id}.');
      }
      items.add(item);
    }
    return List.unmodifiable(items);
  }
}
