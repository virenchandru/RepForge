import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/exercise_catalog.dart';
import '../models/exercise.dart';
import '../models/workout_session.dart';
import '../theme/app_theme.dart';

class ExerciseSelectionScreen extends StatefulWidget {
  const ExerciseSelectionScreen({
    this.session,
    this.excludedExerciseNames = const [],
    this.loadExercises = loadExerciseCatalog,
    super.key,
  });

  final WorkoutSession? session;
  final List<String> excludedExerciseNames;
  final Future<List<Exercise>> Function() loadExercises;

  @override
  State<ExerciseSelectionScreen> createState() =>
      _ExerciseSelectionScreenState();
}

class _ExerciseSelectionScreenState extends State<ExerciseSelectionScreen> {
  final _searchController = TextEditingController();

  late Future<List<Exercise>> _exercisesFuture;
  String _query = '';
  String? _selectedMuscle;
  String? _selectedEquipment;

  @override
  void initState() {
    super.initState();
    _exercisesFuture = widget.loadExercises();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _addExercise(Exercise exercise) {
    if (widget.session != null) {
      widget.session!.addExercise(exercise.name);
      Navigator.pop(context);
    } else {
      Navigator.pop(context, exercise.name);
    }
  }

  bool _isExerciseAlreadyAdded(Exercise exercise) {
    return widget.session?.containsExercise(exercise.name) ??
        widget.excludedExerciseNames.any(
          (name) => name.toLowerCase() == exercise.name.toLowerCase(),
        );
  }

  void _showFullscreenImage(Exercise exercise) {
    final imageAsset = exercise.imageAsset;
    if (imageAsset == null || imageAsset.trim().isEmpty) return;
    final screenSize = MediaQuery.sizeOf(context);

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.zero,
          child: SizedBox(
            width: screenSize.width,
            height: screenSize.height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 5,
                    child: SizedBox(
                      width: screenSize.width,
                      height: screenSize.height,
                      child: Center(
                        child: _buildExerciseImage(
                          exercise,
                          width: screenSize.width,
                          height: screenSize.height,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: IconButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ),
                Positioned(
                  bottom: 24,
                  left: 0,
                  right: 0,
                  child: Text(
                    exercise.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildExerciseImage(
    Exercise exercise, {
    double? width,
    double? height,
    bool compact = false,
  }) {
    final imageAsset = exercise.imageAsset;
    if (imageAsset == null || imageAsset.trim().isEmpty) {
      return _imageFallback(
        'Image is not available offline.',
        compact: compact,
      );
    }

    if (imageAsset.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        imageAsset,
        width: width,
        height: height,
        fit: BoxFit.contain,
        placeholderBuilder: (_) => _imageFallback(null, compact: compact),
        errorBuilder: (_, error, _) => _imageFallback(
          'Could not load local SVG asset "$imageAsset": $error',
          compact: compact,
        ),
      );
    }

    return Image.asset(
      imageAsset,
      width: width,
      height: height,
      fit: BoxFit.contain,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) return child;
        return _imageFallback(null, compact: compact);
      },
      errorBuilder: (_, error, _) => _imageFallback(
        'Could not load local image "$imageAsset": $error',
        compact: compact,
      ),
    );
  }

  Widget _imageFallback(String? message, {required bool compact}) {
    final colors = Theme.of(context).colorScheme;
    final label = message ?? 'Image unavailable.';
    return ColoredBox(
      color: colors.surfaceContainerHigh,
      child: Center(
        child: compact
            ? Tooltip(
                message: label,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.broken_image_outlined, size: 22),
                    SizedBox(height: 2),
                    Text('Unavailable', style: TextStyle(fontSize: 8)),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.broken_image_outlined, size: 48),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Future<void> _showExerciseDetails(Exercise exercise) async {
    final alreadyAdded = _isExerciseAlreadyAdded(exercise);

    final selectedExercise = await showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.8,
            maxChildSize: 0.95,
            builder: (context, scrollController) {
              return Column(
                children: [
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(20),
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.outlineVariant,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          exercise.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: () => _showFullscreenImage(exercise),
                          child: Container(
                            height: 240,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: _buildExerciseImage(
                                exercise,
                                width: double.infinity,
                                height: 240,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: Text(
                            'Tap image to zoom',
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _detailSection(
                          'Equipment',
                          exercise.equipment ?? 'Not available offline',
                        ),
                        _detailSection(
                          'Primary muscles',
                          exercise.primaryMuscles.isEmpty
                              ? 'Not available offline'
                              : exercise.primaryMuscles.join(', '),
                        ),
                        _detailSection(
                          'Secondary muscles',
                          exercise.secondaryMuscles.isEmpty
                              ? 'Not available offline'
                              : exercise.secondaryMuscles.join(', '),
                        ),
                        if (exercise.instructions.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const Text(
                            'Instructions',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (var i = 0; i < exercise.instructions.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(
                                '${i + 1}. ${exercise.instructions[i]}',
                                style: const TextStyle(height: 1.4),
                              ),
                            ),
                        ],
                        if (exercise.videoUrl != null &&
                            exercise.videoExerciseSpecific) ...[
                          const SizedBox(height: 12),
                          Text(
                            'Exercise video available',
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).extension<AppSemanticColors>()!.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: alreadyAdded
                            ? null
                            : () => Navigator.pop(sheetContext, exercise),
                        icon: const Icon(Icons.add),
                        label: Text(
                          alreadyAdded ? 'Already Added' : 'Add Exercise',
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
    if (selectedExercise != null && mounted) {
      _addExercise(selectedExercise);
    }
  }

  Widget _detailSection(String title, String value) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: colors.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _buildExerciseList(List<Exercise> exercises) {
    final muscles =
        exercises
            .expand(
              (exercise) => [
                ...exercise.primaryMuscles,
                ...exercise.secondaryMuscles,
              ],
            )
            .map((muscle) => muscle.trim())
            .where((muscle) => muscle.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final equipmentOptions =
        exercises
            .map((exercise) => exercise.equipment?.trim() ?? '')
            .where((equipment) => equipment.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final filteredExercises = exercises.where((exercise) {
      final matchesQuery = exercise.name.toLowerCase().contains(
        _query.toLowerCase(),
      );
      final exerciseMuscles = [
        ...exercise.primaryMuscles,
        ...exercise.secondaryMuscles,
      ];
      final matchesMuscle =
          _selectedMuscle == null ||
          exerciseMuscles.any(
            (muscle) => muscle.toLowerCase() == _selectedMuscle!.toLowerCase(),
          );
      final matchesEquipment =
          _selectedEquipment == null ||
          exercise.equipment?.toLowerCase() ==
              _selectedEquipment!.toLowerCase();
      return matchesQuery && matchesMuscle && matchesEquipment;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedMuscle ?? '',
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Muscle',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('All muscles'),
                    ),
                    for (final muscle in muscles)
                      DropdownMenuItem(
                        value: muscle,
                        child: Text(
                          _formatFilterLabel(muscle),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(
                    () => _selectedMuscle = value == null || value.isEmpty
                        ? null
                        : value,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedEquipment ?? '',
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Equipment',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('All equipment'),
                    ),
                    for (final equipment in equipmentOptions)
                      DropdownMenuItem(
                        value: equipment,
                        child: Text(equipment, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (value) => setState(
                    () => _selectedEquipment = value == null || value.isEmpty
                        ? null
                        : value,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_selectedMuscle != null || _selectedEquipment != null)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 20, bottom: 8),
              child: TextButton.icon(
                onPressed: () => setState(() {
                  _selectedMuscle = null;
                  _selectedEquipment = null;
                }),
                icon: const Icon(Icons.filter_alt_off),
                label: const Text('Clear filters'),
              ),
            ),
          ),
        Expanded(
          child: filteredExercises.isEmpty
              ? const Center(child: Text('No exercises found.'))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: filteredExercises.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final exercise = filteredExercises[index];
                    final alreadyAdded = _isExerciseAlreadyAdded(exercise);

                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(8),
                        leading: GestureDetector(
                          onTap: () => _showFullscreenImage(exercise),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              width: 64,
                              height: 64,
                              child: _buildExerciseImage(
                                exercise,
                                compact: true,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          exercise.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          exercise.primaryMuscles.isEmpty
                              ? exercise.equipment ?? 'Exercise'
                              : exercise.primaryMuscles.join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: alreadyAdded
                            ? const Chip(label: Text('Added'))
                            : const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 16,
                              ),
                        onTap: () => _showExerciseDetails(exercise),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  String _formatFilterLabel(String value) {
    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Exercise')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value.trim()),
                decoration: InputDecoration(
                  hintText: 'Search exercises',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Exercise>>(
                future: _exercisesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.fitness_center_rounded,
                            color: Theme.of(context).colorScheme.primary,
                            size: 28,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Loading exercise catalog',
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Column(
                      children: [
                        MaterialBanner(
                          content: Text(
                            'Could not load the offline exercise catalog: '
                            '${snapshot.error}',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _exercisesFuture = widget.loadExercises();
                                });
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                        const Expanded(
                          child: Center(
                            child: Text('Exercise catalog is unavailable.'),
                          ),
                        ),
                      ],
                    );
                  }

                  final exercises = snapshot.data ?? const <Exercise>[];

                  return _buildExerciseList(exercises);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
