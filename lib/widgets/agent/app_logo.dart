import 'package:flutter/material.dart';

// Widget : le logo rond de l'ONEE.
// Si l'image est introuvable (asset mal déclaré), on affiche une icône
// à la place : l'application ne plante pas.
class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ClipOval(
      child: Image.asset(
        '../../assets/images/logo_onee.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: size,
          height: size,
          color: colors.primaryContainer,
          child: Icon(Icons.water_drop_outlined,
              size: size * 0.5, color: colors.onPrimaryContainer),
        ),
      ),
    );
  }
}