import 'package:flutter/material.dart';

import '../data/auth_api.dart';
import 'workout_history_detail_screen.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({required this.loadHistory, super.key});

  final Future<List<WorkoutSessionRecord>> Function() loadHistory;

  @override
  State<ProgressScreen> createState() => ProgressScreenState();
}

class ProgressScreenState extends State<ProgressScreen> {
  List<WorkoutSessionRecord>? _sessions;
  String? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final sessions = [...await widget.loadHistory()];
      sessions.sort((a, b) {
        final dateOrder = b.publishedAt.compareTo(a.publishedAt);
        return dateOrder == 0 ? b.id.compareTo(a.id) : dateOrder;
      });
      if (mounted) setState(() => _sessions = sessions);
    } on AuthApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final sessions = _sessions ?? const <WorkoutSessionRecord>[];

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'YOUR ACTIVITY',
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Recent workouts',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.8,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Refresh recent workouts',
                    onPressed: load,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (_isLoading && _sessions == null)
                const SizedBox(
                  height: 180,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null && _sessions == null)
                _ProgressError(message: _error!, onRetry: load)
              else ...[
                if (_error != null) ...[
                  Text(
                    _error!,
                    style: TextStyle(color: colors.error, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                ],
                if (sessions.isEmpty)
                  const _ProgressEmpty(
                    icon: Icons.fitness_center_rounded,
                    message:
                        'Your completed workouts will appear here as a recent activity list.',
                  )
                else
                  for (final session in sessions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: _HistoryItem(
                        session: session,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                WorkoutHistoryDetailScreen(session: session),
                          ),
                        ),
                      ),
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.eyebrow,
    required this.title,
    this.detail,
  });

  final String eyebrow;
  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: TextStyle(
            color: colors.primary,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.3,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: colors.onSurface,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        if (detail != null) ...[
          const SizedBox(height: 3),
          Text(
            detail!,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.sessions});

  final List<WorkoutSessionRecord> sessions;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final activeDays = sessions
        .map((session) {
          final date = session.publishedAt.toLocal();
          return DateTime(date.year, date.month, date.day);
        })
        .toSet()
        .length;
    final today = DateTime.now();
    final weekStart = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(Duration(days: today.weekday - 1));
    final sessionsThisWeek = sessions.where((session) {
      final date = session.publishedAt.toLocal();
      return !DateTime(date.year, date.month, date.day).isBefore(weekStart);
    }).length;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_month_rounded, color: colors.onPrimary),
              const SizedBox(width: 8),
              Text(
                'TRAINING SUMMARY',
                style: TextStyle(
                  color: colors.onPrimary.withValues(alpha: 0.8),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.15,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Flexible(
                child: Text(
                  '${sessions.length}',
                  style: TextStyle(
                    color: colors.onPrimary,
                    fontSize: 48,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.7,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                sessions.length == 1 ? 'workout logged' : 'workouts logged',
                style: TextStyle(
                  color: colors.onPrimary.withValues(alpha: 0.8),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: colors.onPrimary.withValues(alpha: 0.16)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _OverviewMetric(
                  value: '$activeDays',
                  label: 'ACTIVE DAYS',
                ),
              ),
              Container(
                width: 1,
                height: 30,
                color: colors.onPrimary.withValues(alpha: 0.2),
              ),
              Expanded(
                child: _OverviewMetric(
                  value: '$sessionsThisWeek',
                  label: 'THIS WEEK',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _ActivityCalendar(sessions: sessions),
        ],
      ),
    );
  }
}

class _OverviewMetric extends StatelessWidget {
  const _OverviewMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value,
          maxLines: 1,
          style: TextStyle(
            color: colors.onPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.onPrimary.withValues(alpha: 0.7),
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }
}

class _ActivityCalendar extends StatelessWidget {
  const _ActivityCalendar({required this.sessions});

  final List<WorkoutSessionRecord> sessions;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final today = DateTime.now();
    final start = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(const Duration(days: 27));
    final counts = <DateTime, int>{};
    for (final session in sessions) {
      final date = session.publishedAt.toLocal();
      final day = DateTime(date.year, date.month, date.day);
      counts.update(day, (count) => count + 1, ifAbsent: () => 1);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'LAST 4 WEEKS',
          style: TextStyle(
            color: colors.onPrimary.withValues(alpha: 0.8),
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 9),
        for (var week = 0; week < 4; week++) ...[
          if (week > 0) const SizedBox(height: 6),
          Row(
            children: [
              for (var dayIndex = 0; dayIndex < 7; dayIndex++) ...[
                if (dayIndex > 0) const SizedBox(width: 7),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final date = start.add(
                        Duration(days: week * 7 + dayIndex),
                      );
                      final count = counts[date] ?? 0;
                      return Tooltip(
                        message: '${date.month}/${date.day}: $count workouts',
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: count == 0
                                  ? colors.onPrimary.withValues(alpha: 0.14)
                                  : colors.onPrimary.withValues(
                                      alpha: count == 1 ? 0.62 : 0.95,
                                    ),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: count > 0
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 12,
                                    color: colors.primary,
                                  )
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _ExerciseProgress extends StatelessWidget {
  const _ExerciseProgress({required this.trends});

  final List<_ExerciseTrend> trends;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final trend in trends) ...[
          _ExerciseTrendCard(trend: trend),
          if (trend != trends.last) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _ExerciseTrendCard extends StatelessWidget {
  const _ExerciseTrendCard({required this.trend});

  final _ExerciseTrend trend;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final best = trend.best;
    final latest = trend.points.last;
    final change = trend.points.length > 1
        ? trend.points.last.weight -
              trend.points[trend.points.length - 2].weight
        : null;
    final changeColor = change == null || change == 0
        ? colors.onSurfaceVariant
        : change > 0
        ? const Color(0xFF2E9D72)
        : colors.error;
    final changeLabel = change == null
        ? 'One workout logged'
        : change == 0
        ? 'Same as previous'
        : '${change > 0 ? '+' : ''}${_format(change)} kg vs previous';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    trend.exercise,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_format(latest.weight)} kg',
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(
                  child: Text(
                    changeLabel,
                    style: TextStyle(
                      color: changeColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  'Best ${_format(best.weight)} kg',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              width: double.infinity,
              child: CustomPaint(
                painter: _TrendPainter(
                  values: trend.points.map((point) => point.weight).toList(),
                  color: colors.primary,
                  gridColor: colors.outlineVariant,
                  fillColor: colors.primary.withValues(alpha: 0.12),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ChartDate(date: trend.points.first.date),
                _ChartDate(date: latest.date),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartDate extends StatelessWidget {
  const _ChartDate({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) => Text(
    MaterialLocalizations.of(context).formatShortDate(date.toLocal()),
    style: TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      fontSize: 10,
    ),
  );
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter({
    required this.values,
    required this.color,
    required this.gridColor,
    required this.fillColor,
  });

  final List<double> values;
  final Color color;
  final Color gridColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    const horizontalInset = 7.0;
    const verticalInset = 10.0;
    final graphWidth = size.width - horizontalInset * 2;
    final graphHeight = size.height - verticalInset * 2;

    for (var index = 0; index < 4; index++) {
      final y = verticalInset + graphHeight * index / 3;
      canvas.drawLine(
        Offset(horizontalInset, y),
        Offset(size.width - horizontalInset, y),
        Paint()
          ..color = gridColor.withValues(alpha: 0.5)
          ..strokeWidth = 1,
      );
    }

    final minimum = values.reduce((a, b) => a < b ? a : b);
    final maximum = values.reduce((a, b) => a > b ? a : b);
    final range = maximum - minimum;
    final points = <Offset>[
      for (var index = 0; index < values.length; index++)
        Offset(
          horizontalInset +
              graphWidth *
                  (values.length == 1 ? 0.5 : index / (values.length - 1)),
          verticalInset +
              (range == 0
                  ? graphHeight / 2
                  : graphHeight -
                        (values[index] - minimum) / range * graphHeight),
        ),
    ];

    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      line.lineTo(point.dx, point.dy);
    }
    if (points.length > 1) {
      final area = Path.from(line)
        ..lineTo(points.last.dx, size.height - verticalInset)
        ..lineTo(points.first.dx, size.height - verticalInset)
        ..close();
      canvas.drawPath(area, Paint()..color = fillColor);
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    for (var index = 0; index < points.length; index++) {
      canvas.drawCircle(
        points[index],
        index == points.length - 1 ? 4 : 2.5,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.color != color ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.fillColor != fillColor;
}

class _HistoryItem extends StatelessWidget {
  const _HistoryItem({required this.session, required this.onTap});

  final WorkoutSessionRecord session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final exerciseCount = session.entries
        .map((entry) => entry.exerciseName)
        .toSet()
        .length;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.fitness_center_rounded,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${MaterialLocalizations.of(context).formatMediumDate(session.publishedAt.toLocal())} · '
                          '$exerciseCount exercises · ${session.entries.length} sets',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              if (session.entries.isNotEmpty) ...[
                const SizedBox(height: 11),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final entry in session.entries.take(3))
                      _SetPreview(entry: entry),
                    if (session.entries.length > 3)
                      _SetPreview(label: '+${session.entries.length - 3} sets'),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SetPreview extends StatelessWidget {
  const _SetPreview({this.entry, this.label});

  final WorkoutSessionEntry? entry;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text =
        label ??
        '${entry!.exerciseName} · ${entry!.reps} reps'
            '${entry!.weightKg == null ? '' : ' · ${_format(entry!.weightKg!)} kg'}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: colors.onSurfaceVariant,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ProgressEmpty extends StatelessWidget {
  const _ProgressEmpty({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressError extends StatelessWidget {
  const _ProgressError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: Icon(Icons.cloud_off_outlined, color: colors.onSurfaceVariant),
        title: Text(message),
        trailing: IconButton(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ),
    );
  }
}

class _ExercisePoint {
  const _ExercisePoint({required this.date, required this.weight});

  final DateTime date;
  final double weight;
}

class _ExerciseTrend {
  const _ExerciseTrend({required this.exercise, required this.points});

  final String exercise;
  final List<_ExercisePoint> points;

  _ExercisePoint get best =>
      points.reduce((best, point) => point.weight > best.weight ? point : best);
}

List<_ExerciseTrend> _exerciseTrends(List<WorkoutSessionRecord> sessions) {
  final pointsByExercise = <String, List<_ExercisePoint>>{};
  for (final session in sessions) {
    final sessionBest = <String, double>{};
    for (final entry in session.entries) {
      final weight = entry.weightKg;
      if (weight == null || weight <= 0) continue;
      final current = sessionBest[entry.exerciseName];
      if (current == null || weight > current) {
        sessionBest[entry.exerciseName] = weight;
      }
    }
    for (final entry in sessionBest.entries) {
      pointsByExercise
          .putIfAbsent(entry.key, () => [])
          .add(_ExercisePoint(date: session.publishedAt, weight: entry.value));
    }
  }

  final trends = [
    for (final entry in pointsByExercise.entries)
      _ExerciseTrend(
        exercise: entry.key,
        points: entry.value..sort((a, b) => a.date.compareTo(b.date)),
      ),
  ]..sort((a, b) => b.best.weight.compareTo(a.best.weight));
  return trends.take(5).toList();
}

String _format(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toStringAsFixed(1);
