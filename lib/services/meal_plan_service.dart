import '../models/meal_plan.dart';
import 'storage_service.dart';

// Lit et écrit les repas planifiés dans la base Hive
class MealPlanService {
  // Tous les repas planifiés d'UN utilisateur
  List<MealPlan> getAll(String userId) {
    return StorageService.mealPlans.values
        .map((item) => MealPlan.fromMap(item as Map))
        .where((plan) => plan.userId == userId)
        .toList();
  }

  // AJOUTER ou REMPLACER : si l'id existe déjà, "put" écrase l'ancien repas
  Future<void> save(MealPlan plan) async {
    await StorageService.mealPlans.put(plan.id, plan.toMap());
  }

  // RETIRER un repas du planning
  Future<void> delete(String planId) async {
    await StorageService.mealPlans.delete(planId);
  }
}