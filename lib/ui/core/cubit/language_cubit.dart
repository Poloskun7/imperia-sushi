import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AppLanguage {
  armenian(Locale('hy'), 'Հայերեն', 'ՀԱՅ'),
  english(Locale('en'), 'English', 'EN'),
  russian(Locale('ru'), 'Русский', 'RU');

  const AppLanguage(this.locale, this.label, this.code);

  final Locale locale;
  final String label;
  final String code;
}

class LanguageCubit extends Cubit<AppLanguage> {
  LanguageCubit() : super(AppLanguage.russian);

  void select(AppLanguage language) => emit(language);
}
