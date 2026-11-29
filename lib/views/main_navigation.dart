import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home/home_page.dart';
import 'mealplan/meal_calendar_page.dart';
import 'profile/profile_page.dart';
import 'recipe/recipe_list_page.dart';
import 'shopping/shopping_list_page.dart';

// Écran principal : les 5 pages + la barre de navigation du bas
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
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

    return Scaffold(
      // IndexedStack garde chaque page en vie quand on change d'onglet
      body: IndexedStack(index: _index, children: pages),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goToTab,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.sage,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Recettes',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Planning',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Courses',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}