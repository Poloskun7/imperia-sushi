import 'package:material_ui/material_ui.dart';

import '../themes/night_bar_theme.dart';

class ItemStepper extends StatelessWidget {
  const ItemStepper({
    required this.quantity,
    required this.addLabel,
    required this.removeLabel,
    required this.onAdd,
    required this.onRemove,
    this.filled = false,
    super.key,
  });

  final int quantity;
  final bool filled;
  final String addLabel;
  final String removeLabel;
  final VoidCallback onAdd;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = filled ? colors.onPrimary : colors.onSurface;
    final buttonStyle = IconButton.styleFrom(
      backgroundColor: filled ? Colors.transparent : nightBarStepperSurface,
      foregroundColor: foreground,
      minimumSize: const Size.square(38),
      padding: const EdgeInsets.all(8),
      iconSize: 18,
    );
    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          style: buttonStyle,
          tooltip: removeLabel,
          onPressed: onRemove,
          icon: const Icon(Icons.remove),
        ),
        Text(
          '$quantity',
          style: Theme.of(context).textTheme.titleMedium!
              .copyWith(color: foreground),
        ),
        IconButton(
          style: buttonStyle,
          tooltip: addLabel,
          onPressed: onAdd,
          icon: const Icon(Icons.add),
        ),
      ],
    );
    return filled
        ? Material(
            color: colors.primary,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: controls,
          )
        : controls;
  }
}
