import 'package:flutter/material.dart';

import '../data/auth_api.dart';
import '../data/exercise_catalog.dart';
import '../models/exercise.dart';
import '../models/workout_planning.dart';
import '../theme/app_theme.dart';
import '../widgets/fitness_hero_card.dart';
import 'exercise_selection_screen.dart';

class WorkoutHomeScreen extends StatefulWidget {
  const WorkoutHomeScreen({
    required this.onStartEmpty,
    required this.onStartTemplate,
    required this.onStartProgramDay,
    required this.loadTemplates,
    required this.saveTemplate,
    required this.deleteTemplate,
    required this.duplicateTemplate,
    required this.loadPrograms,
    required this.adoptProgram,
    required this.updateProgram,
    required this.loadHistory,
    super.key,
  });

  final VoidCallback onStartEmpty;
  final ValueChanged<WorkoutTemplate> onStartTemplate;
  final void Function(
    UserTrainingProgram program,
    ProgramDay day,
    WorkoutTemplate? template,
  )
  onStartProgramDay;
  final Future<List<WorkoutTemplate>> Function() loadTemplates;
  final Future<WorkoutTemplate> Function(WorkoutTemplate) saveTemplate;
  final Future<void> Function(int) deleteTemplate;
  final Future<WorkoutTemplate> Function(int) duplicateTemplate;
  final Future<List<UserTrainingProgram>> Function() loadPrograms;
  final Future<UserTrainingProgram> Function(
    String programKey,
    List<ProgramDay> schedule,
  )
  adoptProgram;
  final Future<UserTrainingProgram> Function(
    int programId, {
    List<ProgramDay>? schedule,
    bool? isActive,
  })
  updateProgram;
  final Future<List<WorkoutSessionRecord>> Function() loadHistory;

  @override
  State<WorkoutHomeScreen> createState() => _WorkoutHomeScreenState();
}

class _WorkoutHomeScreenState extends State<WorkoutHomeScreen> {
  List<WorkoutTemplate>? _templates;
  List<UserTrainingProgram>? _programs;
  String? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.loadTemplates(),
        widget.loadPrograms(),
      ]);
      if (!mounted) return;
      setState(() {
        _templates = results[0] as List<WorkoutTemplate>;
        _programs = results[1] as List<UserTrainingProgram>;
      });
    } on AuthApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _createTemplate([WorkoutTemplate? template]) async {
    final result = await Navigator.of(context).push<WorkoutTemplate>(
      MaterialPageRoute(
        builder: (_) => TemplateEditorScreen(
          template: template,
          onSave: widget.saveTemplate,
        ),
      ),
    );
    if (result != null) await _load();
  }

  Future<void> _deleteTemplate(WorkoutTemplate template) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete template?'),
        content: Text(
          '“${template.name}” will be removed from your templates.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.deleteTemplate(template.id);
      await _load();
    } on AuthApiException catch (error) {
      if (mounted) _showMessage(error.message);
    }
  }

  Future<void> _duplicateTemplate(WorkoutTemplate template) async {
    try {
      await widget.duplicateTemplate(template.id);
      await _load();
      if (mounted) _showMessage('Template duplicated.');
    } on AuthApiException catch (error) {
      if (mounted) _showMessage(error.message);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final templates = _templates ?? const <WorkoutTemplate>[];
    final programs = _programs ?? const <UserTrainingProgram>[];
    final adopted = {
      for (final program in programs) program.programKey: program,
    };

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              Text(
                'Workout',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Plan your next session and keep your training moving.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 22),
              _StartEmptyCard(onStart: widget.onStartEmpty),
              const SizedBox(height: 28),
              _SectionHeading(
                title: 'My Templates',
                action: 'Create',
                onAction: () => _createTemplate(),
              ),
              const SizedBox(height: 10),
              if (_isLoading && _templates == null)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_error != null && _templates == null)
                _LoadError(message: _error!, onRetry: _load)
              else if (templates.isEmpty)
                _EmptyTemplates(onCreate: () => _createTemplate())
              else
                ...templates.map(
                  (template) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: _TemplateCard(
                      template: template,
                      onStart: () => widget.onStartTemplate(template),
                      onOpen: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TemplateDetailsScreen(
                            template: template,
                            onStart: () => widget.onStartTemplate(template),
                            onEdit: () => _createTemplate(template),
                            onDuplicate: () => _duplicateTemplate(template),
                            onDelete: () => _deleteTemplate(template),
                          ),
                        ),
                      ),
                      onEdit: () => _createTemplate(template),
                      onDuplicate: () => _duplicateTemplate(template),
                      onDelete: () => _deleteTemplate(template),
                    ),
                  ),
                ),
              const SizedBox(height: 22),
              _SectionHeading(title: 'Training Programs'),
              const SizedBox(height: 4),
              Text(
                'Choose a split that fits your week. You can adjust it anytime.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 10),
              for (final definition in trainingProgramCatalog)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: _ProgramCard(
                    definition: definition,
                    adopted: adopted[definition.key],
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProgramDetailsScreen(
                          definition: definition,
                          adopted: adopted[definition.key],
                          templates: templates,
                          loadHistory: widget.loadHistory,
                          onAdopt: widget.adoptProgram,
                          onUpdate: widget.updateProgram,
                          onStartDay: widget.onStartProgramDay,
                          onProgramChanged: _updateProgram,
                        ),
                      ),
                    ),
                  ),
                ),
              if (_isLoading && _templates == null && _programs == null)
                const Padding(
                  padding: EdgeInsets.only(top: 18),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null &&
                  _templates == null &&
                  _programs == null)
                _LoadError(message: _error!, onRetry: _load)
              else if (_error != null &&
                  (_templates != null || _programs != null))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_error!, style: TextStyle(color: colors.error)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _updateProgram(UserTrainingProgram updated) {
    setState(() {
      final programs = [...?_programs];
      final existingIndex = programs.indexWhere(
        (program) => program.id == updated.id,
      );
      if (existingIndex == -1) {
        programs.add(updated);
      } else {
        programs[existingIndex] = updated;
      }
      _programs = programs;
    });
  }
}

class _StartEmptyCard extends StatelessWidget {
  const _StartEmptyCard({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return FitnessHeroCard(
      imageAsset: 'assets/images/strength-training.jpg',
      title: 'Start a workout',
      subtitle: 'Build your session one exercise at a time.',
      buttonLabel: 'Start empty workout',
      onPressed: onStart,
      alignment: const Alignment(0, 0.34),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (action != null)
          TextButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(action!),
          ),
      ],
    );
  }
}

class _EmptyTemplates extends StatelessWidget {
  const _EmptyTemplates({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.view_list_rounded, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Save a workout you repeat as a template for faster starts.',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
            ),
          ),
          TextButton(onPressed: onCreate, child: const Text('Create')),
        ],
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.onStart,
    required this.onOpen,
    required this.onEdit,
    required this.onDuplicate,
    required this.onDelete,
  });

  final WorkoutTemplate template;
  final VoidCallback onStart;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.bolt_rounded, color: colors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${template.exercises.length} exercises',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Start workout',
                onPressed: onStart,
                color: colors.primary,
                icon: const Icon(Icons.play_circle_outline_rounded),
              ),
              PopupMenuButton<String>(
                onSelected: (action) {
                  switch (action) {
                    case 'edit':
                      onEdit();
                    case 'duplicate':
                      onDuplicate();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TemplateDetailsScreen extends StatelessWidget {
  const TemplateDetailsScreen({
    required this.template,
    required this.onStart,
    required this.onEdit,
    required this.onDuplicate,
    required this.onDelete,
    super.key,
  });

  final WorkoutTemplate template;
  final VoidCallback onStart;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Template details'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (action) {
              switch (action) {
                case 'edit':
                  onEdit();
                case 'duplicate':
                  onDuplicate();
                case 'delete':
                  onDelete();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            template.name,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          if (template.description?.isNotEmpty == true) ...[
            const SizedBox(height: 5),
            Text(
              template.description!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 20),
          for (var index = 0; index < template.exercises.length; index++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text(template.exercises[index].exerciseName),
              subtitle: Text(
                '${template.exercises[index].targetSets} sets × '
                '${template.exercises[index].targetReps} reps'
                '${template.exercises[index].targetWeightKg == null ? '' : ' · ${template.exercises[index].targetWeightKg} kg'}',
              ),
            ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Start this workout'),
          ),
        ],
      ),
    );
  }
}

class TemplateEditorScreen extends StatefulWidget {
  const TemplateEditorScreen({
    required this.onSave,
    this.template,
    this.loadExercises = loadExerciseCatalog,
    super.key,
  });

  final WorkoutTemplate? template;
  final Future<WorkoutTemplate> Function(WorkoutTemplate) onSave;
  final Future<List<Exercise>> Function() loadExercises;

  @override
  State<TemplateEditorScreen> createState() => _TemplateEditorScreenState();
}

class _TemplateEditorScreenState extends State<TemplateEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.template?.name ?? '',
  );
  late final _descriptionController = TextEditingController(
    text: widget.template?.description ?? '',
  );
  late final List<_ExerciseDraft> _exercises = [
    for (final exercise
        in widget.template?.exercises ?? const <WorkoutTemplateExercise>[])
      _ExerciseDraft.fromExercise(exercise),
  ];
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    for (final exercise in _exercises) {
      exercise.dispose();
    }
    super.dispose();
  }

  Future<void> _addExercise() async {
    final name = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => ExerciseSelectionScreen(
          excludedExerciseNames: [
            for (final exercise in _exercises) exercise.name,
          ],
          loadExercises: widget.loadExercises,
        ),
      ),
    );
    if (name == null || name.isEmpty || !mounted) return;
    setState(() => _exercises.add(_ExerciseDraft(name: name)));
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    if (_exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one exercise.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final template = WorkoutTemplate(
        id: widget.template?.id ?? 0,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        exercises: [
          for (var index = 0; index < _exercises.length; index++)
            _exercises[index].toExercise(index + 1),
        ],
      );
      final saved = await widget.onSave(template);
      if (mounted) Navigator.pop(context, saved);
    } on AuthApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.template != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit template' : 'Create template'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            TextFormField(
              controller: _nameController,
              maxLength: 120,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Template name'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a template name.'
                  : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              maxLength: 2000,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
              ),
            ),
            const SizedBox(height: 18),
            _SectionHeading(
              title: 'Exercises',
              action: 'Add exercise',
              onAction: _addExercise,
            ),
            if (_exercises.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text('Choose exercises to add to this template.'),
                ),
              )
            else
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _exercises.length,
                onReorderItem: (oldIndex, newIndex) {
                  setState(() {
                    final exercise = _exercises.removeAt(oldIndex);
                    _exercises.insert(newIndex, exercise);
                  });
                },
                itemBuilder: (context, index) {
                  final exercise = _exercises[index];
                  return _ExerciseEditorRow(
                    key: ObjectKey(exercise),
                    index: index,
                    exercise: exercise,
                    onRemove: () => setState(() {
                      _exercises.removeAt(index).dispose();
                    }),
                  );
                },
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving…' : 'Save template'),
        ),
      ),
    );
  }
}

class _ExerciseDraft {
  _ExerciseDraft({
    required this.name,
    int targetSets = 3,
    int targetReps = 8,
    double? targetWeight,
  }) : setsController = TextEditingController(text: '$targetSets'),
       repsController = TextEditingController(text: '$targetReps'),
       weightController = TextEditingController(
         text: targetWeight?.toString() ?? '',
       );

  factory _ExerciseDraft.fromExercise(WorkoutTemplateExercise exercise) =>
      _ExerciseDraft(
        name: exercise.exerciseName,
        targetSets: exercise.targetSets,
        targetReps: exercise.targetReps,
        targetWeight: exercise.targetWeightKg,
      );

  final String name;
  final TextEditingController setsController;
  final TextEditingController repsController;
  final TextEditingController weightController;

  WorkoutTemplateExercise toExercise(int position) => WorkoutTemplateExercise(
    exerciseName: name,
    position: position,
    targetSets: int.parse(setsController.text),
    targetReps: int.parse(repsController.text),
    targetWeightKg: weightController.text.trim().isEmpty
        ? null
        : double.parse(weightController.text),
  );

  void dispose() {
    setsController.dispose();
    repsController.dispose();
    weightController.dispose();
  }
}

class _ExerciseEditorRow extends StatelessWidget {
  const _ExerciseEditorRow({
    required this.index,
    required this.exercise,
    required this.onRemove,
    super.key,
  });

  final int index;
  final _ExerciseDraft exercise;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: key,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.drag_handle_rounded),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    exercise.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  onPressed: onRemove,
                  tooltip: 'Remove exercise',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: _TargetField(
                    label: 'Sets',
                    controller: exercise.setsController,
                    allowDecimal: false,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _TargetField(
                    label: 'Reps',
                    controller: exercise.repsController,
                    allowDecimal: false,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _TargetField(
                    label: 'Weight kg',
                    controller: exercise.weightController,
                    allowDecimal: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TargetField extends StatelessWidget {
  const _TargetField({
    required this.label,
    required this.controller,
    required this.allowDecimal,
  });

  final String label;
  final TextEditingController controller;
  final bool allowDecimal;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label, counterText: ''),
      maxLength: 10,
      validator: (value) {
        if (label == 'Weight kg' && (value == null || value.trim().isEmpty)) {
          return null;
        }
        final number = allowDecimal
            ? double.tryParse(value ?? '')
            : int.tryParse(value ?? '')?.toDouble();
        return number == null ||
                number < 0 ||
                (label != 'Weight kg' && number == 0)
            ? 'Invalid'
            : null;
      },
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({
    required this.definition,
    required this.adopted,
    required this.onTap,
  });

  final TrainingProgramDefinition definition;
  final UserTrainingProgram? adopted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.calendar_month_rounded, color: colors.primary),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                definition.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            if (adopted != null)
              Chip(
                label: Text(adopted!.isActive ? 'Active' : 'Adopted'),
                visualDensity: VisualDensity.compact,
                backgroundColor: colors.primary.withValues(alpha: 0.12),
                side: BorderSide.none,
                labelStyle: TextStyle(
                  color: colors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
        subtitle: Text(
          '${definition.frequency} · ${definition.level}',
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class ProgramDetailsScreen extends StatefulWidget {
  const ProgramDetailsScreen({
    required this.definition,
    required this.adopted,
    required this.templates,
    required this.loadHistory,
    required this.onAdopt,
    required this.onUpdate,
    required this.onStartDay,
    required this.onProgramChanged,
    super.key,
  });

  final TrainingProgramDefinition definition;
  final UserTrainingProgram? adopted;
  final List<WorkoutTemplate> templates;
  final Future<List<WorkoutSessionRecord>> Function() loadHistory;
  final Future<UserTrainingProgram> Function(String, List<ProgramDay>) onAdopt;
  final Future<UserTrainingProgram> Function(
    int, {
    List<ProgramDay>? schedule,
    bool? isActive,
  })
  onUpdate;
  final void Function(UserTrainingProgram, ProgramDay, WorkoutTemplate?)
  onStartDay;
  final ValueChanged<UserTrainingProgram> onProgramChanged;

  @override
  State<ProgramDetailsScreen> createState() => _ProgramDetailsScreenState();
}

class _ProgramDetailsScreenState extends State<ProgramDetailsScreen> {
  late List<ProgramDay> _schedule = [
    ...(widget.adopted?.schedule ?? widget.definition.schedule),
  ];
  List<WorkoutSessionRecord> _sessions = [];
  UserTrainingProgram? _program;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _program = widget.adopted;
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final sessions = await widget.loadHistory();
      if (mounted) setState(() => _sessions = sessions);
    } on AuthApiException {
      // The schedule remains usable when history is temporarily unavailable.
    }
  }

  bool _isCompleted(ProgramDay day) {
    final program = _program;
    if (program == null) return false;
    final now = DateTime.now();
    final monday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - DateTime.monday));
    return _sessions.any((session) {
      final date = session.publishedAt.toLocal();
      return session.userTrainingProgramId == program.id &&
          session.programDay == day.day &&
          !date.isBefore(monday);
    });
  }

  Future<void> _saveSchedule() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final program = _program == null
          ? await widget.onAdopt(widget.definition.key, _schedule)
          : await widget.onUpdate(_program!.id, schedule: _schedule);
      if (!mounted) return;
      setState(() => _program = program);
      widget.onProgramChanged(program);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            program.isActive
                ? 'Schedule saved. Tap a day’s play button to start.'
                : 'Program adopted. Tap a day’s play button to start.',
          ),
        ),
      );
    } on AuthApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _activate() async {
    final program = _program;
    if (program == null || program.isActive) return;
    try {
      final updated = await widget.onUpdate(program.id, isActive: true);
      if (mounted) setState(() => _program = updated);
    } on AuthApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _editDay(int dayNumber) async {
    final current = _schedule.where((day) => day.day == dayNumber).firstOrNull;
    final labelController = TextEditingController(text: current?.label ?? '');
    var selectedTemplateId = current?.templateId;
    final updatedDay = await showDialog<ProgramDay?>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(_weekday(dayNumber)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelController,
                decoration: InputDecoration(
                  labelText: current == null ? 'Rest day' : 'Workout label',
                  hintText: 'e.g. Upper Body',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int?>(
                initialValue: selectedTemplateId,
                decoration: const InputDecoration(
                  labelText: 'Workout template (optional)',
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('No template'),
                  ),
                  for (final template in widget.templates)
                    DropdownMenuItem<int?>(
                      value: template.id,
                      child: Text(template.name),
                    ),
                ],
                onChanged: (value) =>
                    setDialogState(() => selectedTemplateId = value),
              ),
            ],
          ),
          actions: [
            if (current != null)
              TextButton(
                onPressed: () => Navigator.pop(context, null),
                child: const Text('Set rest day'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context, current),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final label = labelController.text.trim();
                if (label.isNotEmpty) {
                  Navigator.pop(
                    context,
                    ProgramDay(
                      day: dayNumber,
                      label: label,
                      templateId: selectedTemplateId,
                    ),
                  );
                }
              },
              child: Text(current == null ? 'Add workout day' : 'Save'),
            ),
          ],
        ),
      ),
    );
    labelController.dispose();
    if (!mounted) return;
    setState(() {
      _schedule.removeWhere((day) => day.day == dayNumber);
      if (updatedDay != null) _schedule.add(updatedDay);
      _schedule.sort((a, b) => a.day.compareTo(b.day));
    });
  }

  @override
  Widget build(BuildContext context) {
    final definition = widget.definition;
    final colors = Theme.of(context).colorScheme;
    final scheduleByDay = {for (final day in _schedule) day.day: day};
    final isAdopted = _program != null;

    return Scaffold(
      appBar: AppBar(title: Text(definition.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            definition.description,
            style: TextStyle(color: colors.onSurfaceVariant, height: 1.45),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              _InfoChip(
                icon: Icons.calendar_today_rounded,
                text: definition.frequency,
              ),
              _InfoChip(
                icon: Icons.trending_up_rounded,
                text: definition.level,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Weekly schedule',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              TextButton(
                onPressed: () =>
                    setState(() => _schedule = [...definition.schedule]),
                child: const Text('Reset'),
              ),
            ],
          ),
          Text(
            'Tap a day to change the workout or mark it as a rest day. Missed days never block your next session.',
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
          ),
          if (isAdopted) ...[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.info_outline_rounded,
                  color: colors.primary,
                ),
                title: const Text('Your program is ready'),
                subtitle: const Text(
                  'Tap a day’s play button to start. Assign one of your workout templates to a day, or start it empty and add exercises.',
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          for (var dayNumber = 1; dayNumber <= 7; dayNumber++)
            _ScheduleDayTile(
              weekday: _weekday(dayNumber),
              day: scheduleByDay[dayNumber],
              completed:
                  scheduleByDay[dayNumber] != null &&
                  _isCompleted(scheduleByDay[dayNumber]!),
              templates: widget.templates,
              onEdit: () => _editDay(dayNumber),
              onStart: isAdopted && scheduleByDay[dayNumber] != null
                  ? () {
                      final day = scheduleByDay[dayNumber]!;
                      widget.onStartDay(
                        _program!,
                        day,
                        widget.templates
                            .where((template) => template.id == day.templateId)
                            .firstOrNull,
                      );
                    }
                  : null,
            ),
          const SizedBox(height: 18),
          if (_program?.isActive == false)
            OutlinedButton(
              onPressed: _activate,
              child: const Text('Set as active program'),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: _saving ? null : _saveSchedule,
          child: Text(
            _saving
                ? 'Saving…'
                : isAdopted
                ? 'Save schedule'
                : 'Adopt this program',
          ),
        ),
      ),
    );
  }
}

class _ScheduleDayTile extends StatelessWidget {
  const _ScheduleDayTile({
    required this.weekday,
    required this.day,
    required this.completed,
    required this.templates,
    required this.onEdit,
    required this.onStart,
  });

  final String weekday;
  final ProgramDay? day;
  final bool completed;
  final List<WorkoutTemplate> templates;
  final VoidCallback onEdit;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final template = templates
        .where((item) => item.id == day?.templateId)
        .firstOrNull;
    return Card(
      margin: const EdgeInsets.only(bottom: 7),
      child: ListTile(
        onTap: onEdit,
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: day == null
                ? colors.surfaceContainerHighest
                : colors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            weekday.substring(0, 1),
            style: TextStyle(
              color: day == null ? colors.onSurfaceVariant : colors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        title: Text(
          day?.label ?? 'Rest day',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          completed
              ? 'Completed this week'
              : template?.name ??
                    (day == null ? 'Recovery' : 'No template · starts empty'),
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11),
        ),
        trailing: onStart == null
            ? Icon(
                completed ? Icons.check_circle_rounded : Icons.edit_outlined,
                color: completed
                    ? Theme.of(context).extension<AppSemanticColors>()!.success
                    : colors.onSurfaceVariant,
                size: 19,
              )
            : IconButton(
                tooltip: template == null
                    ? 'Start empty ${day!.label} workout'
                    : 'Start ${day!.label}',
                onPressed: onStart,
                icon: Icon(
                  Icons.play_circle_outline_rounded,
                  color: colors.primary,
                ),
              ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Chip(
      avatar: Icon(icon, size: 15, color: colors.primary),
      label: Text(text),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.cloud_off_outlined),
        title: Text(message),
        trailing: IconButton(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ),
    );
  }
}

String _weekday(int day) => const [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
][day - 1];
