import 'package:flutter/material.dart';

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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: removeLabel,
          onPressed: onRemove,
          icon: const Icon(Icons.remove),
        ),
        Text('$quantity', style: Theme.of(context).textTheme.titleMedium),
        IconButton(
          tooltip: addLabel,
          onPressed: onAdd,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
