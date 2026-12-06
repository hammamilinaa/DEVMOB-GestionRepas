import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../theme/app_theme.dart';
import '../recipe/favorites_page.dart';

// Page de profil : infos, statistiques, menu et déconnexion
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
        content: Text(ok ? 'Profil mis à jour' : 'Impossible de modifier le nom'),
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