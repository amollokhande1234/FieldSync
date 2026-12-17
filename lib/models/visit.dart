enum VisitOutcome { sale, followUp, noInterest, closed }

class Visit {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    this.note,
    required this.createdAt,
    this.synced = false,
    this.attempts = 0,
    this.lastError,
    this.lastAttemptAt,
    this.photoPath,
    this.syncedAt,
  });
  final String id, shopName;
  final VisitOutcome outcome;
  final String? note;
  final DateTime createdAt;
  final bool synced;
  final int attempts;
  final String? lastError;
  final DateTime? lastAttemptAt;
  final String? photoPath;
  final DateTime? syncedAt;
  Visit copyWith({
    bool? synced,
    int? attempts,
    String? lastError,
    DateTime? lastAttemptAt,
    bool clearError = false,
    String? photoPath,
    bool clearPhoto = false,
    DateTime? syncedAt,
  }) => Visit(
    id: id,
    shopName: shopName,
    outcome: outcome,
    note: note,
    createdAt: createdAt,
    synced: synced ?? this.synced,
    attempts: attempts ?? this.attempts,
    lastError: clearError ? null : lastError ?? this.lastError,
    lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
    photoPath: clearPhoto ? null : photoPath ?? this.photoPath,
    syncedAt: syncedAt ?? this.syncedAt,
  );
  Map<String, Object?> toMap() => {
    'id': id,
    'shopName': shopName,
    'outcome': outcome.name,
    'note': note,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'synced': synced ? 1 : 0,
    'attempts': attempts,
    'lastError': lastError,
    'lastAttemptAt': lastAttemptAt?.toUtc().toIso8601String(),
    'photoPath': photoPath,
    'syncedAt': syncedAt?.toUtc().toIso8601String(),
  };
  factory Visit.fromMap(Map<String, Object?> m) => Visit(
    id: m['id'] as String,
    shopName: m['shopName'] as String,
    outcome: VisitOutcome.values.byName(m['outcome'] as String),
    note: m['note'] as String?,
    createdAt: DateTime.parse(m['createdAt'] as String),
    synced: m['synced'] == 1,
    attempts: m['attempts'] as int,
    lastError: m['lastError'] as String?,
    lastAttemptAt: m['lastAttemptAt'] == null
        ? null
        : DateTime.parse(m['lastAttemptAt'] as String),
    photoPath: m['photoPath'] as String?,
    syncedAt: m['syncedAt'] == null
        ? null
        : DateTime.parse(m['syncedAt'] as String),
  );
}
