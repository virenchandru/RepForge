import 'package:flutter/material.dart';

import '../models/workout_achievement.dart';

Future<void> showWorkoutAchievementDialog(
  BuildContext context,
  List<WorkoutAchievement> achievements,
) async {
  if (achievements.isEmpty) return;

  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Icon(
        Icons.emoji_events_rounded,
        color: Theme.of(context).colorScheme.primary,
        size: 40,
      ),
      title: const Text('Workout personal records'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final achievement in achievements)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.stars_rounded),
              title: Text(achievement.label),
              subtitle: Text(achievement.exerciseName),
              trailing: Text(
                achievement.formattedValue,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Nice!'),
        ),
      ],
    ),
  );
}
