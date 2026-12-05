import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/shopping_item.dart';
import '../services/shopping_service.dart';
import 'auth_provider.dart';
import 'meal_plan_provider.dart';
import 'recipe_provider.dart';

// Garde la liste de courses de la semaine choisie en mémoire
class ShoppingProvider extends ChangeNotifier {
  final ShoppingService _service = ShoppingService();
  final AuthProvider _auth;
  final MealPlanProvider _plans;
  final RecipeProvider _recipes;

  late DateTime _start; // lundi de la semaine
  late DateTime _end; // dimanche de la semaine
  List<ShoppingItem> _items = [];

  ShoppingProvider(this._auth, this._plans, this._recipes) {
    _setWeek(DateTime.now());
    _rebuild();
    // La liste se recalcule quand le planning ou les recettes changent
    _plans.addListener(_onChanged);
    _recipes.addListener(_onChanged);
  }

  // Lecture seule pour les écrans
  List<ShoppingItem> get items => _items;
  DateTime get start => _start;
  DateTime get end => _end;
  int get checkedCount => _items.where((item) => item.checked).length;

  // Choisit la semaine (lundi -> dimanche) qui contient cette date
  void _setWeek(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    _start = day.subtract(Duration(days: day.weekday - 1));
    _end = DateTime(_start.year, _start.month, _start.day + 6);
  }

  String get _periodKey => MealPlanProvider.dateKey(_start);

  // Semaine précédente / suivante / semaine en cours
  void previousWeek() =>
      _changeWeek(DateTime(_start.year, _start.month, _start.day - 7));
  void nextWeek() =>
      _changeWeek(DateTime(_start.year, _start.month, _start.day + 7));
  void currentWeek() => _changeWeek(DateTime.now());

  void _changeWeek(DateTime date) {
    _setWeek(date);
    _rebuild();
    notifyListeners();
  }

  // NOUVEAU : recalcule la liste (bouton "Générer automatiquement")
  void refresh() {
    _rebuild();
    notifyListeners();
  }

  // NOUVEAU : décoche tous les produits
  Future<void> uncheckAll() async {
    final userId = _auth.user?.id;
    if (userId == null) return;
    for (final item in _items.where((item) => item.checked)) {
      await _service.setChecked(userId, _periodKey, item.key, false);
    }
    _rebuild();
    notifyListeners();
  }

  // COCHER / DÉCOCHER un produit
  Future<void> toggleChecked(ShoppingItem item) async {
    final userId = _auth.user?.id;
    if (userId == null) return;
    await _service.setChecked(userId, _periodKey, item.key, !item.checked);
    _rebuild();
    notifyListeners();
  }

  // AJOUTER un produit à la main
  Future<void> addManual({
    required String name,
    required double quantity,
    required String unit,
  }) async {
    final userId = _auth.user?.id;
    if (userId == null || name.trim().isEmpty) return;
    final item = ShoppingItem(
      key: 'manual-${const Uuid().v4()}',
      name: name.trim(),
      quantity: quantity,
      unit: unit,
      isManual: true,
    );
    await _service.saveManual(userId, item);
    _rebuild();
    notifyListeners();
  }

  // SUPPRIMER un produit ajouté à la main
  Future<void> removeManual(ShoppingItem item) async {
    final userId = _auth.user?.id;
    if (userId == null || !item.isManual) return;
    await _service.deleteManual(userId, item);
    await _service.setChecked(userId, _periodKey, item.key, false);
    _rebuild();
    notifyListeners();
  }

  // Recalcule la liste : produits générés + produits manuels, avec les cases cochées
  void _rebuild() {
    final userId = _auth.user?.id;
    if (userId == null) {
      _items = [];
      return;
    }
    final generated = _service.aggregate(
      plans: _plans.plansBetween(_start, _end),
      findRecipe: _recipes.getById,
    );
    final all = [...generated, ..._service.getManual(userId)];
    _items = all
        .map((item) => item.copyWith(
            checked: _service.isChecked(userId, _periodKey, item.key)))
        .toList();
  }

  void _onChanged() {
    _rebuild();
    notifyListeners();
  }

  @override
  void dispose() {
    _plans.removeListener(_onChanged);
    _recipes.removeListener(_onChanged);
    super.dispose();
  }
}