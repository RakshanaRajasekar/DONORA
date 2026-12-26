import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/donation.dart';
import '../state/donara_store.dart';
import '../utils/formatters.dart';

void showReceiptSheet(
  BuildContext context, {
  required Donation donation,
  required DonaraStore store,
  VoidCallback? onEdit,
  VoidCallback? onDelete,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _ReceiptSheetContent(
      donation: donation,
      store: store,
      onEdit: onEdit,
      onDelete: onDelete,
    ),
  );
}

class _ReceiptSheetContent extends StatelessWidget {
  final Donation donation;
  final DonaraStore store;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _ReceiptSheetContent({
    required this.donation,
    required this.store,
    this.onEdit,
    this.onDelete,
  });

  String _receiptText() {
    final donor = store.donorById(donation.donorId);
    final campaign = store.campaignById(donation.campaignId);
    final settings = store.settings;
    return [
      '${settings.organizationName} — Donation Receipt',
      'Receipt No: ${donation.receiptNumber}',
      'Date: ${Formatters.date(donation.date)}',
      'Donor: ${donor?.name ?? 'Unknown Donor'}',
      if (donor != null && donor.email.isNotEmpty) 'Email: ${donor.email}',
      'Campaign: ${campaign?.title ?? 'General Fund'}',
      'Amount: ${store.formatAmount(donation.amount)} (${settings.currencyCode})',
      'Payment Method: ${donation.paymentMethod.label}',
      'Status: ${donation.status.label}',
      if (donation.isRecurring) 'Frequency: Recurring',
      'Tax / Reg ID: ${settings.taxId}',
      if (donation.notes.isNotEmpty) 'Notes: ${donation.notes}',
      '',
      'Thank you for your generous support!',
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final donor = store.donorById(donation.donorId);
    final campaign = store.campaignById(donation.campaignId);
    final settings = store.settings;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.verified_rounded,
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings.organizationName,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          'Official Donation Receipt',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: donation.status.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      donation.status.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: donation.status.color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      store.formatAmount(donation.amount),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: cs.primary,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      donation.receiptNumber,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            letterSpacing: 0.6,
                            color: cs.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _ReceiptRow(label: 'Donor', value: donor?.name ?? 'Unknown'),
              _ReceiptRow(
                label: 'Campaign',
                value: campaign?.title ?? 'General Fund',
              ),
              _ReceiptRow(
                label: 'Date',
                value: Formatters.date(donation.date),
              ),
              _ReceiptRow(
                label: 'Method',
                value: donation.paymentMethod.label,
              ),
              _ReceiptRow(
                label: 'Frequency',
                value: donation.isRecurring ? 'Recurring' : 'One-time',
              ),
              _ReceiptRow(label: 'Tax / Reg ID', value: settings.taxId),
              if (donation.notes.isNotEmpty)
                _ReceiptRow(label: 'Notes', value: donation.notes),
              if (donation.status == DonationStatus.pending) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    await store.markDonationStatus(
                      donation.id,
                      DonationStatus.completed,
                    );
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Donation marked as completed.'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text('Mark as Completed'),
                ),
              ],
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: _receiptText()));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Receipt copied to clipboard.'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy Receipt'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (onEdit != null)
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          onEdit!();
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit'),
                      ),
                    ),
                  if (onDelete != null)
                    Expanded(
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: cs.error,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          onDelete!();
                        },
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Delete'),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  const _ReceiptRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
