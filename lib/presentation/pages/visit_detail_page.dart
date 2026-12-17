import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/visit.dart';
import '../cubit/visits_cubit.dart';

const _ink = Color(0xff171717);
const _muted = Color(0xff777777);
const _line = Color(0xffe5e5e5);
const _canvas = Color(0xfff5f5f5);

class VisitDetailPage extends StatelessWidget {
  const VisitDetailPage({super.key, required this.visit});
  final Visit visit;

  String _outcome(Visit item) => switch (item.outcome) {
    VisitOutcome.sale => 'Sale',
    VisitOutcome.followUp => 'Follow up',
    VisitOutcome.noInterest => 'No interest',
    VisitOutcome.closed => 'Closed',
  };

  String _formatDateTime(BuildContext context, DateTime dateTime) {
    final local = dateTime.toLocal();
    final date = MaterialLocalizations.of(context).formatMediumDate(local);
    final time = TimeOfDay.fromDateTime(local).format(context);
    return '$date · $time';
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<VisitsCubit, VisitsState>(
    builder: (context, state) {
      final current =
          state.visits.where((item) => item.id == visit.id).firstOrNull ??
          visit;
      return _page(context, current);
    },
  );

  Widget _page(BuildContext context, Visit visit) {
    return Scaffold(
      backgroundColor: _canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_ios, color: _ink),
        ),
        title: const Text(
          'Visit details',
          style: TextStyle(color: _ink, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (visit.photoPath != null) ...[
            GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _PhotoViewer(path: visit.photoPath!),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Image.file(
                      File(visit.photoPath!),
                      width: double.infinity,
                      height: 250,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        height: 180,
                        color: const Color(0xffe8e8e8),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.broken_image_outlined,
                          size: 38,
                          color: _muted,
                        ),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.all(12),
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: .65),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Icon(
                        Icons.open_in_full,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  visit.shopName,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                _Pill(text: _outcome(visit), icon: Icons.sell_outlined),
                const SizedBox(height: 22),
                _DetailRow(
                  icon: Icons.event_outlined,
                  label: 'Visit added',
                  value: _formatDateTime(context, visit.createdAt),
                ),
                const SizedBox(height: 15),
                _DetailRow(
                  icon: visit.synced
                      ? Icons.cloud_done_outlined
                      : Icons.cloud_upload_outlined,
                  label: 'Sync status',
                  value: visit.synced
                      ? 'Synced'
                      : visit.lastError != null
                      ? 'Needs retry'
                      : 'Pending',
                ),
                if (visit.syncedAt != null) ...[
                  const SizedBox(height: 15),
                  _DetailRow(
                    icon: Icons.cloud_done_outlined,
                    label: 'Synced to server',
                    value: _formatDateTime(context, visit.syncedAt!),
                  ),
                ],
                if (!visit.synced && visit.lastAttemptAt != null) ...[
                  const SizedBox(height: 15),
                  _DetailRow(
                    icon: Icons.history,
                    label: 'Last sync attempt',
                    value: _formatDateTime(context, visit.lastAttemptAt!),
                  ),
                ],
                const SizedBox(height: 15),
                _DetailRow(
                  icon: Icons.sync,
                  label: 'Upload attempts',
                  value: '${visit.attempts}',
                ),
                if (visit.lastError != null) ...[
                  const SizedBox(height: 15),
                  _DetailRow(
                    icon: Icons.error_outline,
                    label: 'Latest sync issue',
                    value: visit.lastError!,
                    valueColor: _ink,
                  ),
                ],
              ],
            ),
          ),
          if (visit.note?.isNotEmpty == true) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Visit note',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    visit.note!,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PhotoViewer extends StatelessWidget {
  const _PhotoViewer({required this.path});
  final String path;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      leading: IconButton(
        tooltip: 'Close photo',
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.close),
      ),
      title: const Text('Shop front'),
    ),
    body: Center(
      child: InteractiveViewer(
        minScale: .8,
        maxScale: 4,
        child: Image.file(
          File(path),
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const Icon(
            Icons.broken_image_outlined,
            color: Colors.white,
            size: 48,
          ),
        ),
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.icon});
  final String text;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: _canvas,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: _ink),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: _ink,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });
  final IconData icon;
  final String label, value;
  final Color? valueColor;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: _muted),
      const SizedBox(width: 11),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: _muted, fontSize: 11)),
            const SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(
                color: valueColor ?? _ink,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
