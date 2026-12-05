import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/meal_plan_provider.dart';
import 'providers/recipe_provider.dart';
import 'providers/shopping_provider.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'views/auth/auth_gate.dart';

// Point de départ de l'appli
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // obligatoire avant un "await"
  await StorageService.init(); // ouvre la base de données
  await initializeDateFormatting('fr_FR'); // jours et mois en français

  runApp(
    // Rend les providers accessibles dans toute l'appli
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // Ces providers ont besoin d'AuthProvider pour connaître l'utilisateur
        ChangeNotifierProvider(
          create: (context) => RecipeProvider(context.read<AuthProvider>()),
        ),
        ChangeNotifierProvider(
          create: (context) => MealPlanProvider(context.read<AuthProvider>()),
        ),
        // La liste de courses lit le planning et les recettes
        ChangeNotifierProvider(
          create: (context) => ShoppingProvider(
            context.read<AuthProvider>(),
            context.read<MealPlanProvider>(),
            context.read<RecipeProvider>(),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GestionRepas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AuthGate(), // connecté ? navigation : connexion
    );
  }
}