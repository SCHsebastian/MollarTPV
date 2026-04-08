import 'package:feature_invoice/src/presentation/bloc/sync_status_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/sync_status_event.dart';
import 'package:feature_invoice/src/presentation/bloc/sync_status_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Bottom sheet showing AEAT submission queue details.
///
/// Displays a summary header with pending/failed counts and a scrollable
/// list of failed or rejected submissions, each with a visible "Retry" button.
class FailedSubmissionsSheet extends StatelessWidget {
  const FailedSubmissionsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      maxChildSize: 0.85,
      minChildSize: 0.3,
      expand: false,
      builder: (context, scrollController) {
        return BlocBuilder<SyncStatusBloc, SyncStatusState>(
          builder: (context, state) {
            if (state.status == SyncStatusStatus.success &&
                state.queueStatus != null) {
              return _buildContent(
                context,
                scrollController,
                state.queueStatus!,
                state.failedSubmissions,
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    ScrollController scrollController,
    SubmissionQueueStatus status,
    List<SubmissionEntry> submissions,
  ) {
    return Column(
      children: [
        // Handle bar
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        // Header with summary
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Text(
                context.l10n.syncAeatTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              _StatusBadge(
                label: context.l10n.syncPending,
                count: status.pendingCount,
                color: Colors.orange,
              ),
              const SizedBox(width: 8),
              _StatusBadge(
                label: context.l10n.syncFailed,
                count: status.failedCount,
                color: Colors.red,
              ),
            ],
          ),
        ),
        const Divider(),
        // Submissions list
        Expanded(
          child: submissions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        status.allSynced
                            ? Icons.cloud_done
                            : Icons.cloud_upload,
                        size: 48,
                        color: status.allSynced ? Colors.green : Colors.orange,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        status.allSynced
                            ? context.l10n.syncAllSynced
                            : context.l10n.syncSubmissionsPending(
                                status.pendingCount.toString(),
                              ),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: scrollController,
                  itemCount: submissions.length,
                  itemBuilder: (context, index) {
                    final entry = submissions[index];
                    return _SubmissionTile(entry: entry);
                  },
                ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$label: $count',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

class _SubmissionTile extends StatelessWidget {
  const _SubmissionTile({required this.entry});

  final SubmissionEntry entry;

  String _invoiceLabel(BuildContext context, String id) {
    final short = id.length > 8 ? '${id.substring(0, 8)}...' : id;
    return context.l10n.syncInvoiceLabel(short);
  }

  @override
  Widget build(BuildContext context) {
    final isRejected = entry.status == SubmissionStatus.rejected;

    return ListTile(
      leading: Icon(
        isRejected ? Icons.error_outline : Icons.replay,
        color: isRejected ? Colors.red : Colors.orange,
      ),
      title: Text(_invoiceLabel(context, entry.invoiceId)),
      subtitle: Text(
        isRejected
            ? context.l10n.syncRejected(entry.errorCode ?? 'unknown')
            : context.l10n.syncFailedAttempts(entry.attempts.toString()),
      ),
      trailing: FilledButton.tonal(
        onPressed: () {
          context.read<SyncStatusBloc>().add(
            SyncStatusEvent.retrySubmission(entry.id),
          );
        },
        child: Text(context.l10n.retry),
      ),
    );
  }
}
