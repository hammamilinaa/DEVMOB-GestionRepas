import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../models/meal_plan.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/calendar_meal_cell.dart';
import '../../widgets/meal_tile.dart';
import '../recipe/recipe_detail_page.dart';
import 'assign_recipe_page.dart';

// Calendrier des repas : semaine en haut, repas en dessous (vue jour ou semaine)
class MealCalendarPage extends StatefulWidget {
  const MealCalendarPage({super.key});

  @override
  State<MealCalendarPage> createState() => _MealCalendarPageState();
}

class _MealCalendarPageState extends State<MealCalendarPage> {
  DateTime _focusedDay = DateTime.now(); // semaine affichée
  DateTime _selectedDay = DateTime.now(); // jour choisi
  bool _weekView = false; // false = vue jour, true = vue semaine

  // Les 7 jours (lundi -> dimanche) de la semaine affichée
  List<DateTime> _weekDays() {
    final base = DateTime(_focusedDay.year, _focusedDay.month, _focusedDay.day);
    final monday = base.subtract(Duration(days: base.weekday - 1));
    return List.generate(
      7,
      (i) => DateTime(monday.year, monday.month, monday.day + i),
    );
  }

  // Ouvre la page "Choisir une recette" pour un jour et un créneau
  void _openAssign(DateTime date, MealSlot slot) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AssignRecipePage(date: date, slot: slot),
      ),
    );
  }

  // Bouton "Ajouter un repas" : on choisit d'abord le créneau
  Future<void> _chooseSlot() async {
    final slot = await showModalBottomSheet<MealSlot>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Quel repas ?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            for (final slot in MealSlot.values)
              ListTile(
                title: Text(slot.label),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pop(ctx, slot),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (slot != null && mounted) _openAssign(_selectedDay, slot);
  }

  // DÉPLACER un repas (drag and drop) puis confirmer par un message
  Future<void> _move(MealDragData from, DateTime toDate, MealSlot toSlot) async {
    await context.read<MealPlanProvider>().move(
          fromDate: from.date,
          fromSlot: from.slot,
          toDate: toDate,
          toSlot: toSlot,
        );
    if (!mounted) return;
    final dayLabel = DateFormat('EEEE d MMMM', 'fr_FR').format(toDate);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Repas déplacé : ${toSlot.label}, $dayLabel')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plans = context.watch<MealPlanProvider>();
    final recipes = context.watch<RecipeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Calendrier des repas')),
      body: Column(
        children: [
          // Calendrier en vue semaine
          TableCalendar(
            locale: 'fr_FR',
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2100, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: CalendarFormat.week,
            startingDayOfWeek: StartingDayOfWeek.monday,
            availableCalendarFormats: const {CalendarFormat.week: 'Semaine'},
            selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
            // Un point sous chaque jour qui a au moins un repas
            eventLoader: (day) => plans.plansForDate(day),
            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
              });
            },
            // La liste de la vue semaine suit la semaine affichée
            onPageChanged: (focused) => setState(() => _focusedDay = focused),
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
            calendarStyle: const CalendarStyle(
              markerDecoration: BoxDecoration(
                color: AppColors.primaryDark,
                shape: BoxShape.circle,
              ),
            ),
            // Chaque jour est un CalendarMealCell qui accepte un repas déposé
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focused) => CalendarMealCell(
                day: day,
                onDrop: (data, d) => _move(data, d, data.slot),
              ),
              todayBuilder: (context, day, focused) => CalendarMealCell(
                day: day,
                today: true,
                onDrop: (data, d) => _move(data, d, data.slot),
              ),
              selectedBuilder: (context, day, focused) => CalendarMealCell(
                day: day,
                selected: true,
                onDrop: (data, d) => _move(data, d, data.slot),
              ),
            ),
          ),

          // Choix de la vue : Jour ou Semaine
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Jour'),
                  icon: Icon(Icons.today, size: 18),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('Semaine'),
                  icon: Icon(Icons.view_week_outlined, size: 18),
                ),
              ],
              selected: {_weekView},
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: AppColors.primary,
                selectedForegroundColor: Colors.white,
              ),
              onSelectionChanged: (s) => setState(() => _weekView = s.first),
            ),
          ),

          Expanded(
            child: _weekView
                ? _buildWeekView(plans, recipes)
                : _buildDayView(plans, recipes),
          ),
        ],
      ),
    );
  }

  // Petite astuce affichée dès qu'il y a au moins un repas
  Widget _hint(MealPlanProvider plans) {
    if (plans.plans.isEmpty) return const SizedBox.shrink();
    return const Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Text(
        'Astuce : maintenez un repas appuyé puis glissez-le vers un autre repas ou un autre jour.',
        style: TextStyle(color: AppColors.textGrey, fontSize: 12),
      ),
    );
  }

  // VUE JOUR : les 3 créneaux du jour sélectionné
  Widget _buildDayView(MealPlanProvider plans, RecipeProvider recipes) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        _hint(plans),
        for (final slot in MealSlot.values)
          _buildSlot(context, _selectedDay, plans, recipes, slot),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _chooseSlot,
          icon: const Icon(Icons.add, size: 20),
          label: const Text('Ajouter un repas'),
        ),
      ],
    );
  }

  // VUE SEMAINE : ListView de 7 jours, chaque jour contient une ListView de 3 repas
  Widget _buildWeekView(MealPlanProvider plans, RecipeProvider recipes) {
    final days = _weekDays();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      itemCount: days.length + 1, // +1 pour l'astuce en haut
      itemBuilder: (context, index) {
        if (index == 0) return _hint(plans);
        return _buildDayCard(context, days[index - 1], plans, recipes);
      },
    );
  }

  // Un jour de la vue semaine : titre + liste imbriquée de ses 3 repas
  Widget _buildDayCard(BuildContext context, DateTime day,
      MealPlanProvider plans, RecipeProvider recipes) {
    final isSelected = isSameDay(day, _selectedDay);
    final label = DateFormat('EEEE d MMMM', 'fr_FR').format(day);
    final title = label[0].toUpperCase() + label.substring(1);
    final count = plans.plansForDate(day).length;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre du jour : un clic sélectionne ce jour
          InkWell(
            onTap: () => setState(() {
              _selectedDay = day;
              _focusedDay = day;
            }),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 2, 4, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '$count/3 repas',
                    style: const TextStyle(
                        color: AppColors.textGrey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),

          // LISTVIEW IMBRIQUÉE : les 3 repas du jour, puis la recette de chacun
          ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final slot in MealSlot.values)
                _buildSlot(context, day, plans, recipes, slot),
            ],
          ),
        ],
      ),
    );
  }

  // Un créneau d'un jour : repas planifié (déplaçable) ou "Aucun repas planifié"
  Widget _buildSlot(BuildContext context, DateTime date,
      MealPlanProvider plans, RecipeProvider recipes, MealSlot slot) {
    final plan = plans.getPlan(date, slot);
    final recipe = plan == null ? null : recipes.getById(plan.recipeId);

    final tile = MealTile(
      slot: slot,
      recipe: recipe,
      onRemove: plan == null
          ? null
          : () => context.read<MealPlanProvider>().remove(date, slot),
      onTap: () {
        if (recipe == null) {
          // Créneau vide : on choisit une recette
          _openAssign(date, slot);
        } else {
          // Repas planifié : ouvre la recette
          Navigator.of(context).push(
            MaterialPageRoute(
                builder: (_) => RecipeDetailPage(recipeId: recipe.id)),
          );
        }
      },
    );

    // Un repas planifié se déplace en le maintenant appuyé
    Widget content = tile;
    if (recipe != null) {
      final width =
          (MediaQuery.of(context).size.width - 32).clamp(200.0, 500.0);
      content = LongPressDraggable<MealDragData>(
        data: MealDragData(date, slot),
        // Ce qui suit le doigt ou la souris
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: width,
            child: Opacity(
              opacity: 0.92,
              child: MealTile(slot: slot, recipe: recipe, onTap: () {}),
            ),
          ),
        ),
        // L'emplacement d'origine devient pâle pendant le glissement
        childWhenDragging: Opacity(opacity: 0.35, child: tile),
        child: tile,
      );
    }

    // Chaque créneau accepte un repas déposé dessus
    return DragTarget<MealDragData>(
      onWillAcceptWithDetails: (details) =>
          !(isSameDay(details.data.date, date) && details.data.slot == slot),
      onAcceptWithDetails: (details) => _move(details.data, date, slot),
      builder: (context, candidate, rejected) {
        return Container(
          decoration: candidate.isNotEmpty
              ? BoxDecoration(
                  border: Border.all(color: AppColors.primary, width: 2),
                  borderRadius: BorderRadius.circular(14),
                )
              : null,
          child: content,
        );
      },
    );
  }
}