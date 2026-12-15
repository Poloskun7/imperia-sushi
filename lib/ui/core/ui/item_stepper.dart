import 'package:material_ui/material_ui.dart';

import '../themes/night_bar_theme.dart';

class ItemStepper extends StatelessWidget {
  const ItemStepper({
    required this.quantity,
    required this.addLabel,
    required this.removeLabel,
    required this.onAdd,
    required this.onRemove,
    super.key,
  });

  final int quantity;
  final String addLabel;
  final String removeLabel;
  final VoidCallback onAdd;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final buttonStyle = IconButton.styleFrom(
      backgroundColor: nightBarStepperSurface,
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      minimumSize: const Size.square(38),
      padding: const EdgeInsets.all(8),
      iconSize: 18,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          style: buttonStyle,
          tooltip: removeLabel,
          onPressed: onRemove,
          icon: const Icon(Icons.remove),
        ),
        Text('$quantity', style: Theme.of(context).textTheme.titleMedium),
        IconButton(
          style: buttonStyle,
          tooltip: addLabel,
          onPressed: onAdd,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
