class Exercise {
  const Exercise({
    required this.name,
    this.equipment,
    this.primaryMuscles = const [],
    this.secondaryMuscles = const [],
    this.instructions = const [],
    this.imageAsset,
    this.videoUrl,
    this.videoExerciseSpecific = false,
  });

  final String name;
  final String? equipment;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final List<String> instructions;
  final String? imageAsset;
  final String? videoUrl;
  final bool videoExerciseSpecific;

  factory Exercise.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    if (name is! String || name.trim().isEmpty) {
      throw const FormatException('Exercise catalog entry has no valid name.');
    }

    return Exercise(
      name: name,
      equipment: json['equipment'] is String
          ? json['equipment'] as String
          : null,
      primaryMuscles: _stringList(json['primaryMuscles']),
      secondaryMuscles: _stringList(json['secondaryMuscles']),
      instructions: _stringList(json['instructions']),
      imageAsset: json['imageAsset'] is String
          ? json['imageAsset'] as String
          : null,
      videoUrl: json['videoUrl'] is String ? json['videoUrl'] as String : null,
      videoExerciseSpecific: json['videoExerciseSpecific'] == true,
    );
  }
}

List<String> _stringList(Object? value) {
  if (value is! List) return const [];
  return value.whereType<String>().toList(growable: false);
}
