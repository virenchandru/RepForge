import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../data/auth_api.dart';
import '../models/workout_session.dart';

class PublishWorkoutScreen extends StatefulWidget {
  const PublishWorkoutScreen({
    required this.session,
    required this.onPublish,
    this.initialTitle,
    this.workoutTemplateId,
    this.userTrainingProgramId,
    this.programDay,
    super.key,
  });

  final WorkoutSession session;
  final Future<WorkoutSessionRecord> Function({
    required String title,
    required List<WorkoutSetPayload> entries,
    XFile? photo,
    int? workoutTemplateId,
    int? userTrainingProgramId,
    int? programDay,
  })
  onPublish;
  final String? initialTitle;
  final int? workoutTemplateId;
  final int? userTrainingProgramId;
  final int? programDay;

  @override
  State<PublishWorkoutScreen> createState() => _PublishWorkoutScreenState();
}

class _PublishWorkoutScreenState extends State<PublishWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(
    text: widget.initialTitle ?? '',
  );
  final _picker = ImagePicker();
  XFile? _photo;
  Uint8List? _photoBytes;
  String? _publishError;
  bool _isPublishing = false;

  void _showPublishError(String message) {
    setState(() => _publishError = message);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    try {
      final photo = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 82,
        maxWidth: 1600,
      );
      if (photo == null || !mounted) return;
      final bytes = await photo.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photo = photo;
        _photoBytes = bytes;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'Gagal membuka galeri foto.')),
      );
    }
  }

  Future<void> _publish() async {
    if (_isPublishing) return;
    if (!_formKey.currentState!.validate()) {
      _showPublishError('Judul workout wajib diisi.');
      return;
    }

    final entries = <WorkoutSetPayload>[];
    for (final exercise in widget.session.exercises) {
      for (final set in exercise.sets) {
        final reps = int.tryParse(set.reps.trim());
        if (reps == null || reps < 1 || reps > 1000) {
          _showPublishError('Periksa reps: isi angka 1–1000.');
          return;
        }

        final weightText = set.weightKg.trim();
        final weightKg = weightText.isEmpty
            ? null
            : double.tryParse(weightText);
        if (weightText.isNotEmpty &&
            (weightKg == null || weightKg < 0 || weightKg > 999999.99)) {
          _showPublishError('Periksa beban: isi angka kg yang valid.');
          return;
        }

        entries.add(
          WorkoutSetPayload(
            exerciseName: exercise.name,
            setNumber: set.number,
            reps: reps,
            weightKg: weightKg,
          ),
        );
      }
    }

    setState(() {
      _isPublishing = true;
      _publishError = null;
    });
    try {
      final workout = await widget.onPublish(
        title: _titleController.text.trim(),
        entries: entries,
        photo: _photo,
        workoutTemplateId: widget.workoutTemplateId,
        userTrainingProgramId: widget.userTrainingProgramId,
        programDay: widget.programDay,
      );
      if (mounted) Navigator.pop(context, workout);
    } on AuthApiException catch (error) {
      if (mounted) _showPublishError(error.message);
    } finally {
      if (mounted) setState(() => _isPublishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Publish Workout')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                key: const ValueKey<String>('workout-title'),
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: 'Judul workout',
                  hintText: 'Contoh: Leg day',
                  errorStyle: TextStyle(
                    color: colors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul workout wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Text(
                'FOTO WORKOUT (OPSIONAL)',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              if (_photoBytes case final bytes?)
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.memory(
                    bytes,
                    height: 220,
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                )
              else
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    Icons.photo_outlined,
                    size: 44,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isPublishing ? null : _choosePhoto,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(_photo == null ? 'Pilih foto' : 'Ganti foto'),
                    ),
                  ),
                  if (_photo != null) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Hapus foto',
                      onPressed: _isPublishing
                          ? null
                          : () => setState(() {
                              _photo = null;
                              _photoBytes = null;
                            }),
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 22),
              Text(
                '${widget.session.exercises.length} latihan · '
                '${widget.session.setCount} set',
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              for (final exercise in widget.session.exercises)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Text(
                    '${exercise.name} · '
                    '${exercise.sets.map((set) => set.reps).join('/')} reps',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ),
              const SizedBox(height: 22),
              if (_publishError case final error?) ...[
                Container(
                  key: const ValueKey<String>('publish-error'),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
              FilledButton.icon(
                onPressed: _isPublishing ? null : _publish,
                icon: _isPublishing
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.onPrimary,
                        ),
                      )
                    : const Icon(Icons.publish_rounded),
                label: Text(
                  _isPublishing ? 'Publishing...' : 'Publish workout',
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
