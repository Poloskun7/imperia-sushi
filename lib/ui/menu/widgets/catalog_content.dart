import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/menu_item.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../menu_cubit.dart';

class CatalogContent extends StatelessWidget {
  const CatalogContent({required this.builder, super.key});

  final Widget Function(List<MenuItem> items) builder;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;

    return switch (context.watch<MenuCubit>().state) {
      MenuLoading() => const Center(child: CircularProgressIndicator()),
      MenuLoaded(:final items) => builder(items),
      MenuUnavailable() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(strings.menuError, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: context.read<MenuCubit>().load,
                child: Text(strings.retry),
              ),
            ],
          ),
        ),
      ),
    };
  }
}
