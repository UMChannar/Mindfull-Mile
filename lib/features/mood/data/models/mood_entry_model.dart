import 'dart:convert';

import 'package:mindful_mile/features/mood/domain/entities/mood_entry.dart';

final class MoodEntryModel {
  const MoodEntryModel({
    required this.id,
    required this.score,
    required this.tags,
    required this.note,
    required this.dateKey,
    required this.createdAtMs,
  });

  factory MoodEntryModel.fromMap(Map<String, Object?> map) {
    final rawTags = map['tags'] as String? ?? '[]';
    final decoded = (jsonDecode(rawTags) as List<dynamic>).cast<String>();
    return MoodEntryModel(
      id: map['id']! as String,
      score: map['score']! as int,
      tags: decoded,
      note: map['note'] as String? ?? '',
      dateKey: map['date']! as String,
      createdAtMs: map['created_at']! as int,
    );
  }

  final String id;
  final int score;
  final List<String> tags;
  final String note;
  final String dateKey;
  final int createdAtMs;

  MoodEntry toEntity() => MoodEntry(
    id: id,
    score: score,
    tags: tags,
    note: note,
    dateKey: dateKey,
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs, isUtc: true),
  );
}
