import 'package:material_ui/material_ui.dart';

import '../models/donation.dart';
import '../state/donara_store.dart';
import '../widgets/donation_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/receipt_sheet.dart';
import 'add_donation_sheet.dart';

class DonationsScreen extends StatefulWidget {
  final DonaraStore store;
  const DonationsScreen({super.key, required this.store});

  @override
  State<DonationsScreen> createState() => _DonationsScreenState();
}

class _DonationsScreenState extends State<DonationsScreen> {
  String _query = '';
  DonationStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final donations = widget.store.donations.where((d) {
      if (_statusFilter != null && d.status != _statusFilter) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        final donor = widget.store.donorById(d.donorId)?.name ?? '';
        final campaign = widget.store.campaignById(d.campaignId)?.title ?? '';
        return d.receiptNumber.toLowerCase().contains(q) ||
            donor.toLowerCase().contains(q) ||
            campaign.toLowerCase().contains(q) ||
            d.paymentMethod.label.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final filteredSum = donations
        .where((d) => d.status != DonationStatus.refunded)
        .fold(0.0, (s, d) => s + d.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Donations'),
        actions: [
          IconButton(
            tooltip: 'Record Donation',
            onPressed: () =>
                showAddDonationSheet(context, store: widget.store),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search donor, campaign, receipt...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _statusFilter == null,
                  onSelected: (_) => setState(() => _statusFilter = null),
                ),
                const SizedBox(width: 8),
                ...DonationStatus.values.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(s.label),
                      selected: _statusFilter == s,
                      onSelected: (_) => setState(() => _statusFilter = s),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${donations.length} ${donations.length == 1 ? 'entry' : 'entries'}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const Spacer(),
                Text(
                  'Subtotal: ${widget.store.formatAmount(filteredSum)}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
          Expanded(
            child: donations.isEmpty
                ? EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No donations found',
                    subtitle: _query.isEmpty
                        ? 'Record a donation to build your ledger.'
                        : 'Try another search term or status filter.',
                    actionLabel: 'Record Donation',
                    onAction: () =>
                        showAddDonationSheet(context, store: widget.store),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                    itemCount: donations.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      final donation = donations[i];
                      return DonationTile(
                        donation: donation,
                        store: widget.store,
                        onTap: () => showReceiptSheet(
                          context,
                          donation: donation,
                          store: widget.store,
                          onEdit: () => showAddDonationSheet(
                            context,
                            store: widget.store,
                            existing: donation,
                          ),
                          onDelete: () async {
                            await widget.store.deleteDonation(donation.id);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
