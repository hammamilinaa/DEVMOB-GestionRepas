import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart' show isSameDay;
import '../models/meal_plan.dart';
import '../theme/app_theme.dart';

// Ce qu'on transporte pendant le glissement : d'où vient le repas
class MealDragData {
  final DateTime date;
  final MealSlot slot;

  const MealDragData(this.date, this.slot);
}

// Case d'un jour dans le calendrier : accepte un repas déposé dessus
class CalendarMealCell extends StatelessWidget {
  final DateTime day;
  final bool selected; // jour choisi (vert foncé)
  final bool today; // aujourd'hui (vert clair)
  // Appelée quand un repas est déposé sur ce jour
  final void Function(MealDragData data, DateTime day) onDrop;

  const CalendarMealCell({
    super.key,
    required this.day,
    required this.onDrop,
    this.selected = false,
    this.today = false,
  });

  @override
  Widget build(BuildContext context) {
    return DragTarget<MealDragData>(
      // On refuse un dépôt sur le jour d'origine
      onWillAcceptWithDetails: (details) => !isSameDay(details.data.date, day),
      onAcceptWithDetails: (details) => onDrop(details.data, day),
      builder: (context, candidate, rejected) {
        final hovering = candidate.isNotEmpty; // un repas survole ce jour

        Color? background;
        if (hovering) {
          background = AppColors.peach;
        } else if (selected) {
          background = AppColors.primary;
        } else if (today) {
          background = AppColors.sage;
        }

        Color textColor = AppColors.text;
        if (selected && !hovering) {
          textColor = Colors.white;
        } else if (today) {
          textColor = AppColors.primaryDark;
        }

        return Container(
          margin: const EdgeInsets.all(6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            shape: BoxShape.circle,
            border:
                hovering ? Border.all(color: AppColors.primary, width: 2) : null,
          ),
          child: Text('${day.day}', style: TextStyle(color: textColor)),
        );
      },
    );
  }
}