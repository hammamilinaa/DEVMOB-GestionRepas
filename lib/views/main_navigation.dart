import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home/home_page.dart';
import 'mealplan/meal_calendar_page.dart';
import 'profile/profile_page.dart';
import 'recipe/recipe_list_page.dart';
import 'shopping/shopping_list_page.dart';

// Un onglet de la navigation (icône normale, icône sélectionnée, texte)
class _Tab {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const _Tab(this.icon, this.selectedIcon, this.label);
}

// Écran principal : les 5 pages + la navigation
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  // En dessous de cette largeur : barre en bas. Au-dessus : barre à gauche.
  static const _wideBreakpoint = 800.0;
  // Largeur maximale du contenu sur un grand écran
  static const _maxContentWidth = 1000.0;

  // Les 5 onglets, dans le même ordre que les pages
  static const _tabs = [
    _Tab(Icons.home_outlined, Icons.home, 'Accueil'),
    _Tab(Icons.menu_book_outlined, Icons.menu_book, 'Recettes'),
    _Tab(Icons.calendar_month_outlined, Icons.calendar_month, 'Planning'),
    _Tab(Icons.shopping_cart_outlined, Icons.shopping_cart, 'Courses'),
    _Tab(Icons.person_outline, Icons.person, 'Profil'),
  ];

  int _index = 0; // onglet affiché (0 = Accueil)

  // Change d'onglet (utilisé par les raccourcis de l'accueil)
  void _goToTab(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    // Les 5 pages, dans le même ordre que les onglets
    final pages = [
      HomePage(onGoToTab: _goToTab),
      const RecipeListPage(),
      const MealCalendarPage(),
      const ShoppingListPage(),
      const ProfilePage(),
    ];

    // IndexedStack garde chaque page en vie quand on change d'onglet.
    // Le contenu est centré et limité en largeur sur les grands écrans.
    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: IndexedStack(index: _index, children: pages),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _wideBreakpoint;

        // GRAND ÉCRAN : barre de navigation à gauche
        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: _goToTab,
                  backgroundColor: Colors.white,
                  indicatorColor: AppColors.sage,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final tab in _tabs)
                      NavigationRailDestination(
                        icon: Icon(tab.icon),
                        selectedIcon: Icon(tab.selectedIcon),
                        label: Text(tab.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1, color: AppColors.border),
                Expanded(child: content),
              ],
            ),
          );
        }

        // PETIT ÉCRAN : barre de navigation en bas
        return Scaffold(
          body: content,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _goToTab,
            backgroundColor: Colors.white,
            indicatorColor: AppColors.sage,
            destinations: [
              for (final tab in _tabs)
                NavigationDestination(
                  icon: Icon(tab.icon),
                  selectedIcon: Icon(tab.selectedIcon),
                  label: tab.label,
                ),
            ],
          ),
        );
      },
    );
  }
}