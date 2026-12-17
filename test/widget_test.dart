import 'package:flutter_test/flutter_test.dart';
import 'package:amol_assignment/models/visit.dart';

void main() {
  test('visit persists UTC timestamp, outcome, and photo path', () {
    final v = Visit(
      id: 'id',
      shopName: 'Shop',
      outcome: VisitOutcome.followUp,
      createdAt: DateTime.utc(2026, 1, 2),
      photoPath: '/app/visit_photos/id.jpg',
      synced: true,
      syncedAt: DateTime.utc(2026, 1, 2, 12),
    );
    final restored = Visit.fromMap(v.toMap());
    expect(restored.id, 'id');
    expect(restored.outcome, VisitOutcome.followUp);
    expect(restored.createdAt.isUtc, true);
    expect(restored.photoPath, '/app/visit_photos/id.jpg');
    expect(restored.synced, isTrue);
    expect(restored.syncedAt, DateTime.utc(2026, 1, 2, 12));
  });
}
