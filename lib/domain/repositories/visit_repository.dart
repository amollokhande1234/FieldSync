import '../../models/visit.dart';

abstract interface class VisitRepository {
  Future<List<Visit>> today();
  Future<void> add(Visit visit);
  Future<void> sync();
  Future<void> close();
}
