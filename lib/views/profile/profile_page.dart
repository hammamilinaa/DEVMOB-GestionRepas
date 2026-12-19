import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/meal_plan.dart';
import '../../providers/auth_provider.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../theme/app_theme.dart';
import '../recipe/favorites_page.dart';

// Page de profil : infos, statistiques, graphique, menu et déconnexion
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  // Ouvre la fenêtre pour changer le nom
  Future<void> _editName(BuildContext context, String current) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initial: current),
    );
    if (newName == null || !context.mounted) return;

    final ok = await context.read<AuthProvider>().updateName(newName);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text(ok ? 'Profil mis à jour' : 'Impossible de modifier le nom'),
      ),
    );
  }

  // Demande confirmation avant de se déconnecter
  Future<void> _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text('Vous pourrez vous reconnecter à tout moment.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Se déconnecter',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final recipes = context.watch<RecipeProvider>();
    final plans = context.watch<MealPlanProvider>();

    final name = user?.name ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    // Nombre de repas planifiés pour chaque créneau (pour le graphique)
    final countBySlot = {
      for (final slot in MealSlot.values)
        slot: plans.plans.where((plan) => plan.slot == slot).length,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          // Avatar, nom, email
          Row(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.sage,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 3 compteurs
          Row(
            children: [
              _StatCard(
                color: AppColors.primary,
                textColor: Colors.white,
                value: recipes.recipes.length,
                label: 'Recettes',
              ),
              const SizedBox(width: 10),
              _StatCard(
                color: AppColors.peach,
                value: recipes.favorites.length,
                label: 'Favoris',
              ),
              const SizedBox(width: 10),
              _StatCard(
                color: AppColors.sage,
                value: plans.plans.length,
                label: 'Repas planifiés',
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Graphique : répartition des repas par créneau
          _MealChartCard(counts: countBySlot),
          const SizedBox(height: 20),

          // Menu
          _MenuRow(
            icon: Icons.person_outline,
            color: AppColors.sage,
            title: 'Modifier mon profil',
            onTap: () => _editName(context, name),
          ),
          _MenuRow(
            icon: Icons.favorite_border,
            color: AppColors.peach,
            title: 'Mes favoris',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const FavoritesPage()),
            ),
          ),
          _MenuRow(
            icon: Icons.info_outline,
            color: AppColors.sage,
            title: 'À propos',
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'GestionRepas',
              applicationVersion: '1.0.0',
              applicationLegalese:
                  'Planifiez vos repas, gérez vos recettes et générez vos listes de courses.',
            ),
          ),
          const SizedBox(height: 20),

          // Bouton de déconnexion
          OutlinedButton(
            onPressed: () => _confirmLogout(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }
}

// Carte du graphique : camembert + légende
class _MealChartCard extends StatelessWidget {
  final Map<MealSlot, int> counts; // nombre de repas planifiés par créneau

  const _MealChartCard({required this.counts});

  // Une couleur par créneau (la même dans le camembert et dans la légende)
  Color _color(MealSlot slot) {
    switch (slot) {
      case MealSlot.breakfast:
        return const Color(0xFFE39A6B);
      case MealSlot.lunch:
        return AppColors.primary;
      case MealSlot.dinner:
        return const Color(0xFF5E7FA3);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold<int>(0, (sum, value) => sum + value);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Répartition de vos repas',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'Quantité de repas planifiés par type de repas',
              style: TextStyle(color: AppColors.textGrey, fontSize: 12),
            ),
            const SizedBox(height: 16),

            // Aucun repas planifié : un message à la place du graphique
            if (total == 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Planifiez des repas dans l\'onglet Planning\npour voir la répartition.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textGrey, height: 1.4),
                  ),
                ),
              )
            else
              Row(
                children: [
                  // Le camembert
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 28,
                        sections: [
                          for (final slot in MealSlot.values)
                            // On n'affiche pas les parts vides
                            if (counts[slot]! > 0)
                              PieChartSectionData(
                                value: counts[slot]!.toDouble(),
                                color: _color(slot),
                                radius: 46,
                                title: '${counts[slot]}',
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),

                  // La légende
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final slot in MealSlot.values)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: _color(slot),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(slot.label,
                                      style: const TextStyle(fontSize: 13)),
                                ),
                                Text(
                                  '${counts[slot]}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        const Divider(height: 16),
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Total',
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textGrey)),
                            ),
                            Text('$total',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// Carte de statistique : un chiffre et son titre
class _StatCard extends StatelessWidget {
  final Color color;
  final Color textColor;
  final int value;
  final String label;

  const _StatCard({
    required this.color,
    this.textColor = AppColors.text,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 12, color: textColor)),
          ],
        ),
      ),
    );
  }
}

// Une ligne du menu
class _MenuRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final VoidCallback onTap;

  const _MenuRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: AppColors.primaryDark),
        ),
        title:
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textGrey),
      ),
    );
  }
}

// Fenêtre pour modifier le nom
class _EditNameDialog extends StatefulWidget {
  final String initial;

  const _EditNameDialog({required this.initial});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Modifier mon profil'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Votre nom'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: () {
            final text = _ctrl.text.trim();
            if (text.isNotEmpty) Navigator.pop(context, text);
          },
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}