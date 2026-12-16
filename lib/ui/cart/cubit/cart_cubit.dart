import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/models/cart.dart';
import '../../../domain/models/menu_item.dart';

class CartCubit extends Cubit<Cart> {
  CartCubit() : super(const Cart.empty());

  void add(MenuItem item) => emit(state.add(item));
  void addAll(Iterable<CartLine> lines) => emit(state.addAll(lines));
  void removeOne(String id) => emit(state.removeOne(id));
  void complete(Cart submitted) => emit(state.afterSubmitting(submitted));
}
