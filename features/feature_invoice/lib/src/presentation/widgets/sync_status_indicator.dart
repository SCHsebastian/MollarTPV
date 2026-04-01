import 'package:feature_invoice/src/presentation/bloc/sync_status_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/sync_status_state.dart';
import 'package:feature_invoice/src/presentation/pages/failed_submissions_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// Compact sync status indicator for the app scaffold.
///
/// Shows:
/// - Green cloud-done icon when all invoices are synced with AEAT.
/// - Orange cloud-upload icon with pending count while submissions
///   are in flight.
/// - Red warning icon with failure count when submissions have failed/been rejected.
///
/// Tapping the indicator opens a bottom sheet with queue details and retry
/// buttons.
class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SyncStatusBloc, SyncStatusState>(
      builder: (context, state) {
        if (state.status == SyncStatusStatus.initial ||
            state.status == SyncStatusStatus.loading) {
          return const _IndicatorChip(
            icon: Icons.cloud_queue,
            color: Colors.grey,
            label: '...',
          );
        }
        if (state.status == SyncStatusStatus.failure) {
          return const _IndicatorChip(
            icon: Icons.cloud_off,
            color: Colors.red,
            label: 'Error',
          );
        }
        // success — queueStatus is guaranteed to be non-null
        return _buildLoaded(context, state.queueStatus!);
      },
    );
  }

  Widget _buildLoaded(BuildContext context, SubmissionQueueStatus status) {
    final (icon, color, label) = switch (status) {
      _ when status.allSynced => (Icons.cloud_done, Colors.green, 'AEAT'),
      _ when status.hasIssues => (
        Icons.warning_amber_rounded,
        Colors.red,
        '${status.failedCount + status.rejectedCount}',
      ),
      _ => (Icons.cloud_upload, Colors.orange, '${status.pendingCount}'),
    };

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _showDetails(context),
      child: _IndicatorChip(icon: icon, color: color, label: label),
    );
  }

  void _showDetails(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: context.read<SyncStatusBloc>(),
        child: const FailedSubmissionsSheet(),
      ),
    );
  }
}

class _IndicatorChip extends StatelessWidget {
  const _IndicatorChip({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
