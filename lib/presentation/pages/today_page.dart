import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/visit.dart';
import '../cubit/visits_cubit.dart';
import 'visit_detail_page.dart';
import 'visit_form_page.dart';

const _black = Color(0xff171717);
const _grey = Color(0xff777777);
const _border = Color(0xffe7e7e7);
const _canvas = Color(0xfff5f5f5);

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  String _outcome(VisitOutcome outcome) => switch (outcome) {
    VisitOutcome.sale => 'Sale',
    VisitOutcome.followUp => 'Follow up',
    VisitOutcome.noInterest => 'No interest',
    VisitOutcome.closed => 'Closed',
  };

  Future<void> _openForm(BuildContext context) async {
    final saved = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const VisitFormPage()));
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved. Will sync when online.')),
      );
    }
  }

  void _showNotifications(BuildContext context, VisitsState state) {
    final synced = state.visits.where((visit) => visit.synced).length;
    final pending = state.visits
        .where((visit) => !visit.synced && visit.lastError == null)
        .length;
    final failed = state.visits
        .where((visit) => visit.lastError != null)
        .length;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sync status',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 18),
              _NotificationRow(
                icon: Icons.check_circle_outline,
                label: 'Synced',
                value: synced,
              ),
              _NotificationRow(
                icon: Icons.schedule_outlined,
                label: 'Pending',
                value: pending,
              ),
              _NotificationRow(
                icon: Icons.sync_problem_outlined,
                label: 'Needs retry',
                value: failed,
              ),
              if (state.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    state.error!,
                    style: const TextStyle(color: _grey),
                  ),
                ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    context.read<VisitsCubit>().sync();
                  },
                  icon: const Icon(Icons.sync),
                  label: const Text('Sync now'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _canvas,
    appBar: AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      titleSpacing: 20,
      title: const Row(
        children: [
          Icon(Icons.storefront_outlined, size: 22, color: _black),
          SizedBox(width: 10),
          Text(
            'Field Visits',
            style: TextStyle(
              color: _black,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      actions: [
        BlocBuilder<VisitsCubit, VisitsState>(
          builder: (context, state) => Row(
            children: [
              Tooltip(
                message: state.offline ? 'Offline' : 'Network available',
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    state.offline ? Icons.wifi_off_rounded : Icons.wifi_rounded,
                    color: _black,
                    size: 21,
                  ),
                ),
              ),
              IconButton(
                tooltip: state.syncing ? 'Syncing visits' : 'Sync now',
                onPressed: () => context.read<VisitsCubit>().sync(),
                icon: state.syncing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _black,
                        ),
                      )
                    : const Icon(Icons.sync_rounded, color: _black),
              ),
              IconButton(
                tooltip: 'Notifications and sync status',
                onPressed: () => _showNotifications(context, state),
                icon: Badge(
                  isLabelVisible:
                      state.error != null ||
                      state.visits.any((visit) => !visit.synced),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: _black,
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _openForm(context),
      backgroundColor: _black,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add),
      label: const Text('Log a visit'),
    ),
    body: BlocBuilder<VisitsCubit, VisitsState>(
      builder: (context, state) {
        final pending = state.visits.where((visit) => !visit.synced).length;
        return RefreshIndicator(
          onRefresh: context.read<VisitsCubit>().sync,
          color: _black,
          child: ListView(
            physics: BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
            children: [
              Text(
                'Today',
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(color: _black, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 5),
              Text(
                '${state.visits.length} visits · $pending pending',
                style: const TextStyle(color: _grey, fontSize: 14),
              ),
              if (state.offline) ...[
                const SizedBox(height: 18),
                const _NoticeCard(
                  icon: Icons.wifi_off_rounded,
                  text: 'Offline. Visits are saved and will sync when the network returns.',
                ),
              ],
              if (state.error != null) ...[
                const SizedBox(height: 12),
                _NoticeCard(
                  icon: Icons.error_outline,
                  text: state.error!,
                  onRetry: context.read<VisitsCubit>().refresh,
                ),
              ],
              const SizedBox(height: 22),
              if (state.loading && state.visits.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 90),
                  child: Center(
                    child: CircularProgressIndicator(color: _black),
                  ),
                )
              else if (state.visits.isEmpty)
                const _EmptyVisits()
              else
                ...state.visits.map(
                  (visit) => _VisitCard(
                    visit: visit,
                    outcome: _outcome(visit.outcome),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => VisitDetailPage(visit: visit),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({
    required this.visit,
    required this.outcome,
    required this.onTap,
  });
  final Visit visit;
  final String outcome;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay.fromDateTime(visit.createdAt.toLocal())
        .format(context);
    final synced = visit.synced;
    final error = visit.lastError != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0b000000),
              blurRadius: 12,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: visit.photoPath == null
                      ? Container(
                          color: _canvas,
                          child: const Icon(
                            Icons.store_outlined,
                            color: _black,
                          ),
                        )
                      : Image.file(
                          File(visit.photoPath!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: _canvas,
                            child: const Icon(
                              Icons.broken_image_outlined,
                              color: _grey,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      visit.shopName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _black,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$outcome  ·  $time',
                      style: const TextStyle(color: _grey, fontSize: 12),
                    ),
                    if (visit.note?.isNotEmpty == true) ...[
                      const SizedBox(height: 7),
                      Text(
                        visit.note!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: _grey, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _SyncPill(
                label: synced
                    ? 'Synced'
                    : error
                    ? 'Will retry'
                    : 'Pending',
                icon: synced
                    ? Icons.check_circle_outline
                    : error
                    ? Icons.sync_problem_outlined
                    : Icons.schedule_outlined,
                synced: synced,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SyncPill extends StatelessWidget {
  const _SyncPill({
    required this.label,
    required this.icon,
    required this.synced,
  });
  final String label;
  final IconData icon;
  final bool synced;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
    decoration: BoxDecoration(
      color: synced ? _black : const Color(0xfff3f3f3),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: synced ? _black : _border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: synced ? Colors.white : _black),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: synced ? Colors.white : _black,
          ),
        ),
      ],
    ),
  );
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.icon, required this.text, this.onRetry});
  final IconData icon;
  final String text;
  final Future<void> Function()? onRetry;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xffeeeeee),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Icon(icon, size: 19, color: _black),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: _black, fontSize: 12),
          ),
        ),
        if (onRetry != null)
          IconButton(
            tooltip: 'Retry',
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, color: _black),
          ),
      ],
    ),
  );
}

class _EmptyVisits extends StatelessWidget {
  const _EmptyVisits();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 24),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: _border),
    ),
    child: const Column(
      children: [
        Icon(Icons.store_mall_directory_outlined, color: _grey, size: 30),
        SizedBox(height: 12),
        Text(
          'No visits yet today',
          style: TextStyle(color: _black, fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 5),
        Text(
          'Tap “Log a visit” to add the first one.',
          textAlign: TextAlign.center,
          style: TextStyle(color: _grey, fontSize: 12),
        ),
      ],
    ),
  );
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final int value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      children: [
        Icon(icon, size: 18, color: _grey),
        const SizedBox(width: 12),
        Expanded(child: Text(label)),
        Text('$value', style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}
