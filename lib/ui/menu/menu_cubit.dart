import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/models/menu_item.dart';
import '../../domain/repositories/menu_repository.dart';

sealed class MenuState {
  const MenuState();
}

class MenuLoading extends MenuState {
  const MenuLoading();
}

class MenuUnavailable extends MenuState {
  const MenuUnavailable();
}

class MenuLoaded extends MenuState {
  const MenuLoaded(this.items);

  final List<MenuItem> items;
}

class MenuCubit extends Cubit<MenuState> {
  MenuCubit(this._repository) : super(const MenuLoading());

  final MenuRepository _repository;

  Future<void> load() async {
    emit(const MenuLoading());
    try {
      final items = await _repository.loadMenu();
      if (!isClosed) emit(MenuLoaded(items));
    } catch (_) {
      if (!isClosed) emit(const MenuUnavailable());
    }
  }
}
