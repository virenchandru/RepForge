import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/exercise.dart';

const _catalogAssetPath = 'assets/exercises/catalog.json';

Future<List<Exercise>> loadExerciseCatalog() async {
  final content = await rootBundle.loadString(_catalogAssetPath);
  final decoded = jsonDecode(content);
  if (decoded is! List) {
    throw const FormatException('Exercise catalog must be a JSON list.');
  }

  return decoded
      .map((entry) {
        if (entry is! Map<String, dynamic>) {
          throw const FormatException(
            'Every exercise catalog entry must be a JSON object.',
          );
        }
        return Exercise.fromJson(entry);
      })
      .toList(growable: false);
}
