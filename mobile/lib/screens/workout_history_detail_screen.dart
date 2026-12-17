import 'package:flutter/material.dart';

import '../data/auth_api.dart';
import '../data/exercise_catalog.dart';
import '../models/exercise.dart';
import '../widgets/exercise_thumbnail.dart';

class WorkoutHistoryDetailScreen extends StatefulWidget {
  const WorkoutHistoryDetailScreen({required this.session, super.key});

  final WorkoutSessionRecord session;

  @override
  State<WorkoutHistoryDetailScreen> createState() =>
      _WorkoutHistoryDetailScreenState();
}

class _WorkoutHistoryDetailScreenState
    extends State<WorkoutHistoryDetailScreen> {
  late final Future<List<Exercise>> _exerciseCatalog = loadExerciseCatalog();

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final exercises = <String, List<WorkoutSessionEntry>>{};
    for (final entry in session.entries) {
      exercises.putIfAbsent(entry.exerciseName, () => []).add(entry);
    }
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Workout Details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  MaterialLocalizations.of(
                    context,
                  ).formatMediumDate(session.publishedAt.toLocal()),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onPrimaryContainer.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _SummaryMetric(
                      label: 'Exercises',
                      value: '${exercises.length}',
                    ),
                    const SizedBox(width: 24),
                    _SummaryMetric(
                      label: 'Sets',
                      value: '${session.entries.length}',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          for (final exercise in exercises.entries) ...[
            _ExerciseHistoryCard(
              exerciseName: exercise.key,
              entries: exercise.value,
              catalog: _exerciseCatalog,
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onPrimaryContainer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: color.withValues(alpha: 0.78)),
        ),
      ],
    );
  }
}

class _ExerciseHistoryCard extends StatelessWidget {
  const _ExerciseHistoryCard({
    required this.exerciseName,
    required this.entries,
    required this.catalog,
  });

  final String exerciseName;
  final List<WorkoutSessionEntry> entries;
  final Future<List<Exercise>> catalog;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ExerciseThumbnail(exerciseName: exerciseName, catalog: catalog),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    exerciseName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${entries.length} ${entries.length == 1 ? 'set' : 'sets'}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const SizedBox(width: 42, child: _TableLabel('SET')),
                const Expanded(child: _TableLabel('REPS')),
                const _TableLabel('WEIGHT'),
              ],
            ),
            const SizedBox(height: 8),
            for (final entry in [
              ...entries,
            ]..sort((a, b) => a.setNumber.compareTo(b.setNumber)))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 42,
                        child: Text(
                          '${entry.setNumber}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '${entry.reps}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      SizedBox(
                        width: 76,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            entry.weightKg == null
                                ? '—'
                                : '${_formatWeight(entry.weightKg!)} kg',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TableLabel extends StatelessWidget {
  const _TableLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.6,
    ),
  );
}

String _formatWeight(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toString();
