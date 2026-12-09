class SeedEntry {
  const SeedEntry({
    this.id,
    required this.name,
    required this.seed,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String seed;
  final DateTime createdAt;

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'seed': seed,
        'created_at': createdAt.toIso8601String(),
      };

  factory SeedEntry.fromMap(Map<String, Object?> map) => SeedEntry(
        id: map['id'] as int?,
        name: map['name'] as String,
        seed: map['seed'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
