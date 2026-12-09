class RunEntry {
  const RunEntry({
    this.id,
    required this.durationMs,
    required this.seed,
    required this.completedAt,
    required this.splits,
  });

  final int? id;
  final int durationMs;
  final String seed;
  final DateTime completedAt;
  final List<String> splits;

  Map<String, Object?> toMap() => {
        'id': id,
        'duration_ms': durationMs,
        'seed': seed,
        'completed_at': completedAt.toIso8601String(),
        'splits': splits.join('|'),
      };

  factory RunEntry.fromMap(Map<String, Object?> map) => RunEntry(
        id: map['id'] as int?,
        durationMs: map['duration_ms'] as int,
        seed: map['seed'] as String,
        completedAt: DateTime.parse(map['completed_at'] as String),
        splits: (map['splits'] as String)
            .split('|')
            .where((value) => value.isNotEmpty)
            .toList(),
      );
}
