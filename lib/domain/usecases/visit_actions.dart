import '../../models/visit.dart';
import '../repositories/visit_repository.dart';

class VisitActions {
  const VisitActions(this.repository);
  final VisitRepository repository;
  Future<List<Visit>> load() => repository.today();
  Future<void> add(Visit v) => repository.add(v);
  Future<void> sync() => repository.sync();
}
