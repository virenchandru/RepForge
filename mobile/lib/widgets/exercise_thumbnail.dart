import 'package:flutter/material.dart';

import '../models/exercise.dart';

class ExerciseThumbnail extends StatelessWidget {
  const ExerciseThumbnail({
    required this.exerciseName,
    required this.catalog,
    this.size = 58,
    super.key,
  });

  final String exerciseName;
  final Future<List<Exercise>> catalog;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: SizedBox(
        width: size,
        height: size,
        child: FutureBuilder<List<Exercise>>(
          future: catalog,
          builder: (context, snapshot) {
            String? imageAsset;
            for (final exercise in snapshot.data ?? const <Exercise>[]) {
              if (exercise.name.toLowerCase() == exerciseName.toLowerCase()) {
                imageAsset = exercise.imageAsset;
                break;
              }
            }
            if (imageAsset == null || snapshot.hasError) {
              return ColoredBox(
                color: colors.primaryContainer,
                child: Icon(
                  Icons.fitness_center_rounded,
                  color: colors.onPrimaryContainer,
                ),
              );
            }
            return Image.asset(
              imageAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => ColoredBox(
                color: colors.primaryContainer,
                child: Icon(
                  Icons.fitness_center_rounded,
                  color: colors.onPrimaryContainer,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
