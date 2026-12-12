import '../models/menu_item.dart';

abstract interface class MenuRepository {
  Future<List<MenuItem>> loadMenu();
}
