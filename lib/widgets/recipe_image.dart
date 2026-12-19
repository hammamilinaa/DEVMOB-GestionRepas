import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Affiche la photo d'une recette, d'où qu'elle vienne :
// - "assets/images/..." : photo intégrée à l'appli (recettes de départ)
// - "http..."           : adresse web
// - autre               : photo choisie dans la galerie
// Si l'image est absente ou illisible, on affiche une icône à la place.
class RecipeImage extends StatelessWidget {
  final String? path;
  final BoxFit fit;

  const RecipeImage({super.key, required this.path, this.fit = BoxFit.cover});

  // Icône affichée quand il n'y a pas de photo
  Widget _placeholder() {
    return Container(
      color: AppColors.sage,
      child: const Center(
        child: Icon(Icons.restaurant, size: 36, color: AppColors.primary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = path;
    if (p == null || p.isEmpty) return _placeholder();

    Widget errorBuilder(BuildContext c, Object e, StackTrace? s) =>
        _placeholder();

    if (p.startsWith('assets/')) {
      return Image.asset(p, fit: fit, errorBuilder: errorBuilder);
    }
    if (p.startsWith('http') || kIsWeb) {
      return Image.network(p, fit: fit, errorBuilder: errorBuilder);
    }
    return Image.file(File(p), fit: fit, errorBuilder: errorBuilder);
  }
}