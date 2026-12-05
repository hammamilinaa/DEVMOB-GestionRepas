import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/shopping_item.dart';
import '../../providers/shopping_provider.dart';
import '../../theme/app_theme.dart';

// Liste de courses : semaine, produits à cocher, ajout manuel
class ShoppingListPage extends StatelessWidget {
  const ShoppingListPage({super.key});

  // "Semaine du 1 déc. au 7 déc."
  String _weekLabel(ShoppingProvider provider) {
    final format = DateFormat('d MMM', 'fr_FR');
    return 'Semaine du ${format.format(provider.start)} au ${format.format(provider.end)}';
  }

  // Ouvre la fenêtre d'ajout d'un produit
  void _openAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // pour monter au-dessus du clavier
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _AddItemSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();
    final items = provider.items;

    return Scaffold(
      appBar: AppBar(title: const Text('Liste de courses')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Sélecteur de semaine
          Row(
            children: [
              IconButton(
                tooltip: 'Semaine précédente',
                icon: const Icon(Icons.chevron_left),
                onPressed: provider.previousWeek,
              ),
              Expanded(
                child: GestureDetector(
                  onTap: provider.currentWeek, // un clic revient à cette semaine
                  child: Text(
                    _weekLabel(provider),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Semaine suivante',
                icon: const Icon(Icons.chevron_right),
                onPressed: provider.nextWeek,
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Bouton "Générer automatiquement" + "Tout décocher"
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    provider.refresh();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(items.isEmpty
                            ? 'Aucun repas planifié cette semaine'
                            : 'Liste mise à jour'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.autorenew, size: 20),
                  label: const Text('Générer automatiquement'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(46),
                    textStyle: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                tooltip: 'Tout décocher',
                icon: const Icon(Icons.remove_done),
                onPressed: provider.checkedCount == 0 ? null : provider.uncheckAll,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Titre + compteur de produits cochés
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Produits',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              if (items.isNotEmpty)
                Text(
                  '${provider.checkedCount}/${items.length} cochés',
                  style: const TextStyle(
                      color: AppColors.textGrey, fontSize: 12),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Liste vide ou liste des produits
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Text(
                "Aucun produit pour cette semaine.\nPlanifiez des repas dans l'onglet Planning, la liste se remplit toute seule.",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textGrey, height: 1.4),
              ),
            )
          else
            for (final item in items) _buildItem(context, provider, item),

          const SizedBox(height: 12),

          // Bouton "Ajouter un produit"
          ElevatedButton.icon(
            onPressed: () => _openAddSheet(context),
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Ajouter un produit'),
          ),
        ],
      ),
    );
  }

  // Une ligne : case à cocher, nom, quantité
  Widget _buildItem(
      BuildContext context, ShoppingProvider provider, ShoppingItem item) {
    final tile = Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: CheckboxListTile(
        value: item.checked,
        onChanged: (_) => provider.toggleChecked(item),
        activeColor: AppColors.primary,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(
          item.name,
          style: TextStyle(
            decoration: item.checked ? TextDecoration.lineThrough : null,
            color: item.checked ? AppColors.textGrey : AppColors.text,
          ),
        ),
        subtitle: item.isManual
            ? const Text('Ajouté à la main',
                style: TextStyle(fontSize: 11, color: AppColors.textGrey))
            : null,
        secondary: Text(
          item.quantityLabel,
          style: const TextStyle(
              color: AppColors.textGrey, fontWeight: FontWeight.w600),
        ),
      ),
    );

    // Les produits ajoutés à la main se suppriment en les glissant
    if (!item.isManual) return tile;
    return Dismissible(
      key: ValueKey(item.key),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => provider.removeManual(item),
      child: tile,
    );
  }
}

// Fenêtre d'ajout d'un produit (nom, quantité, unité)
class _AddItemSheet extends StatefulWidget {
  const _AddItemSheet();

  @override
  State<_AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<_AddItemSheet> {
  static const _units = ['pièce', 'g', 'kg', 'ml', 'L', 'c.à.s', 'c.à.c'];

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController(text: '1');
  String _unit = 'pièce';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _quantityCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<ShoppingProvider>().addManual(
          name: _nameCtrl.text,
          quantity:
              double.tryParse(_quantityCtrl.text.replaceAll(',', '.')) ?? 1,
          unit: _unit,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Remonte la fenêtre quand le clavier s'ouvre
      padding: EdgeInsets.fromLTRB(
          16, 20, 16, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ajouter un produit',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameCtrl,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Ex : Yaourts'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Entrez le nom du produit'
                  : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantityCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(hintText: 'Quantité'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _unit,
                    isExpanded: true,
                    items: _units
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (u) => setState(() => _unit = u ?? 'pièce'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _save, child: const Text('Ajouter')),
          ],
        ),
      ),
    );
  }
}