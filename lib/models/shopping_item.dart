// Un produit de la liste de courses
class ShoppingItem {
  final String key; // identifiant : "farine|g" ou "manual-..." pour un ajout manuel
  final String name;
  final double quantity;
  final String unit;
  final bool checked; // true si déjà acheté (case cochée)
  final bool isManual; // true si ajouté à la main par l'utilisateur

  const ShoppingItem({
    required this.key,
    required this.name,
    required this.quantity,
    required this.unit,
    this.checked = false,
    this.isManual = false,
  });

  // Copie du produit avec un champ modifié
  ShoppingItem copyWith({double? quantity, String? unit, bool? checked}) {
    return ShoppingItem(
      key: key,
      name: name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      checked: checked ?? this.checked,
      isManual: isManual,
    );
  }

  // Texte affiché à droite du produit : "1.1 kg", "5 pièce"
  String get quantityLabel {
    final rounded = double.parse(quantity.toStringAsFixed(2));
    final text = rounded == rounded.roundToDouble()
        ? rounded.toInt().toString()
        : rounded.toString();
    return '$text $unit';
  }

  // Produit -> Map (pour Hive, uniquement les produits ajoutés à la main)
  Map<String, dynamic> toMap() {
    return {'key': key, 'name': name, 'quantity': quantity, 'unit': unit};
  }

  // Map -> produit manuel
  factory ShoppingItem.fromMap(Map map) {
    return ShoppingItem(
      key: map['key'],
      name: map['name'],
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'],
      isManual: true,
    );
  }
}