import 'package:flutter/material.dart';
import '../models/meal_plan.dart';
import '../services/meal_plan_service.dart';
import 'auth_provider.dart';

// Garde le planning de l'utilisateur connecté en mémoire
class MealPlanProvider extends ChangeNotifier {
  final MealPlanService _service = MealPlanService();
  final AuthProvider _auth;

  List<MealPlan> _plans = [];

  MealPlanProvider(this._auth) {
    _load();
    // Quand l'utilisateur change (connexion, déconnexion), on recharge
    _auth.addListener(_onAuthChanged);
  }

  // Lecture seule pour les écrans
  List<MealPlan> get plans => _plans;

  // Transforme une date en texte : 2026-11-05
  static String dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  // Tous les repas planifiés d'un jour
  List<MealPlan> plansForDate(DateTime date) {
    final key = dateKey(date);
    return _plans.where((plan) => plan.date == key).toList();
  }

  // Le repas planifié pour un jour et un créneau (null = rien de prévu)
  MealPlan? getPlan(DateTime date, MealSlot slot) {
    final key = dateKey(date);
    for (final plan in _plans) {
      if (plan.date == key && plan.slot == slot) return plan;
    }
    return null;
  }

  // Les repas planifiés entre deux dates (utile pour la liste de courses)
  List<MealPlan> plansBetween(DateTime start, DateTime end) {
    final startKey = dateKey(start);
    final endKey = dateKey(end);
    // Les dates sont au format AAAA-MM-JJ : la comparaison de texte suffit
    return _plans
        .where((plan) =>
            plan.date.compareTo(startKey) >= 0 &&
            plan.date.compareTo(endKey) <= 0)
        .toList();
  }

  // Construit un repas planifié (un seul par jour et par créneau)
  MealPlan _buildPlan(
      String userId, DateTime date, MealSlot slot, String recipeId) {
    final key = dateKey(date);
    return MealPlan(
      id: '${userId}_${key}_${slot.name}',
      userId: userId,
      date: key,
      slot: slot,
      recipeId: recipeId,
    );
  }

  // ASSIGNER une recette à un jour et un créneau (remplace l'ancienne)
  Future<void> assign({
    required DateTime date,
    required MealSlot slot,
    required String recipeId,
  }) async {
    final userId = _auth.user?.id;
    if (userId == null) return;

    await _service.save(_buildPlan(userId, date, slot, recipeId));
    _load();
    notifyListeners();
  }

  // NOUVEAU : DÉPLACER un repas vers un autre jour et/ou un autre créneau
  // Si le créneau visé est déjà occupé, les deux repas sont échangés.
  Future<void> move({
    required DateTime fromDate,
    required MealSlot fromSlot,
    required DateTime toDate,
    required MealSlot toSlot,
  }) async {
    final userId = _auth.user?.id;
    if (userId == null) return;

    // Même endroit : rien à faire
    if (dateKey(fromDate) == dateKey(toDate) && fromSlot == toSlot) return;

    final from = getPlan(fromDate, fromSlot);
    if (from == null) return;
    final to = getPlan(toDate, toSlot);

    // La recette déplacée prend la place visée
    await _service.save(_buildPlan(userId, toDate, toSlot, from.recipeId));

    if (to != null) {
      // Créneau occupé : l'ancienne recette prend la place de départ (échange)
      await _service.save(_buildPlan(userId, fromDate, fromSlot, to.recipeId));
    } else {
      // Créneau libre : la place de départ devient vide
      await _service.delete(from.id);
    }

    _load();
    notifyListeners();
  }

  // RETIRER le repas d'un jour et d'un créneau
  Future<void> remove(DateTime date, MealSlot slot) async {
    final plan = getPlan(date, slot);
    if (plan == null) return;
    await _service.delete(plan.id);
    _load();
    notifyListeners();
  }

  // Recharge la liste depuis Hive pour l'utilisateur connecté
  void _load() {
    final userId = _auth.user?.id;
    _plans = userId == null ? [] : _service.getAll(userId);
  }

  void _onAuthChanged() {
    _load();
    notifyListeners();
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}