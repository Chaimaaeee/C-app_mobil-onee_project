import 'package:flutter/material.dart';

// Widget : titre d'une fenêtre avec la croix pour fermer.
class SmcDialogTitle extends StatelessWidget {
  final String title;

  const SmcDialogTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: c.primary,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Fermer',
          icon: Icon(Icons.close, color: c.onSurfaceVariant),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}