import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:uuid/uuid.dart';

import '../../models/visit.dart';
import '../../domain/usecases/visit_actions.dart';

class VisitsState {
  const VisitsState({
    this.visits = const [],
    this.loading = false,
    this.saving = false,
    this.syncing = false,
    this.error,
    this.offline = true,
  });
  final List<Visit> visits;
  final bool loading, saving, syncing, offline;
  final String? error;
  VisitsState copyWith({
    List<Visit>? visits,
    bool? loading,
    bool? saving,
    bool? syncing,
    bool? offline,
    String? error,
    bool clearError = false,
  }) => VisitsState(
    visits: visits ?? this.visits,
    loading: loading ?? this.loading,
    saving: saving ?? this.saving,
    syncing: syncing ?? this.syncing,
    offline: offline ?? this.offline,
    error: clearError ? null : error ?? this.error,
  );
}

class VisitsCubit extends Cubit<VisitsState> with WidgetsBindingObserver {
  VisitsCubit(this.actions) : super(const VisitsState()) {
    WidgetsBinding.instance.addObserver(this);
  }
  final VisitActions actions;
  StreamSubscription<List<ConnectivityResult>>? _connection;
  Timer? _retryTicker;
  Future<void>? _syncFlight;
  Future<void> start() async {
    await refresh();
    try {
      final initial = await Connectivity().checkConnectivity();
      final offline = initial.every((r) => r == ConnectivityResult.none);
      emit(state.copyWith(offline: offline));
      if (!offline) await sync();
    } catch (_) {
      emit(state.copyWith(offline: true));
    }
    _connection = Connectivity().onConnectivityChanged.listen((results) {
      final offline = results.every((r) => r == ConnectivityResult.none);
      emit(state.copyWith(offline: offline));
      if (!offline) unawaited(sync());
    });
    // DB timestamps determine due time, so polling survives app restarts without an in-memory retry queue.
    _retryTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!state.offline && state.visits.any((v) => !v.synced)) {
        unawaited(sync());
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(refresh());
      if (!this.state.offline) unawaited(sync());
    }
  }

  Future<void> refresh() async {
    emit(state.copyWith(loading: true));
    try {
      emit(
        state.copyWith(
          visits: await actions.load(),
          loading: false,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          loading: false,
          error: 'Could not load saved visits: $e',
        ),
      );
    }
  }

  Future<void> save(
    String shop,
    VisitOutcome outcome,
    String? note, {
    String? photoPath,
  }) async {
    emit(state.copyWith(saving: true, clearError: true));
    try {
      await actions.add(
        Visit(
          id: const Uuid().v4(),
          shopName: shop.trim(),
          outcome: outcome,
          note: note?.trim().isEmpty == true ? null : note?.trim(),
          createdAt: DateTime.now().toUtc(),
          photoPath: photoPath,
        ),
      );
      await refresh();
      emit(state.copyWith(saving: false));
      if (!state.offline) unawaited(sync());
    } catch (e) {
      emit(state.copyWith(saving: false, error: 'Could not save visit: $e'));
    }
  }

  Future<void> sync() {
    if (_syncFlight != null) return _syncFlight!;
    final future = _doSync();
    _syncFlight = future;
    return future.whenComplete(() => _syncFlight = null);
  }

  Future<void> _doSync() async {
    emit(state.copyWith(syncing: true));
    try {
      await actions.sync();
      await refresh();
    } catch (e) {
      emit(state.copyWith(error: 'Sync could not access saved visits: $e'));
    } finally {
      emit(state.copyWith(syncing: false));
    }
  }

  @override
  Future<void> close() async {
    WidgetsBinding.instance.removeObserver(this);
    _retryTicker?.cancel();
    await _connection?.cancel();
    await super.close();
  }
}
