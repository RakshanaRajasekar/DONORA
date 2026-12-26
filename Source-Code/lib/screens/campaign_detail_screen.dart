import 'package:material_ui/material_ui.dart';

import '../state/donara_store.dart';
import '../utils/formatters.dart';
import '../widgets/donation_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/receipt_sheet.dart';
import 'add_donation_sheet.dart';
import 'campaigns_screen.dart';

class CampaignDetailScreen extends StatelessWidget {
  final String campaignId;
  final DonaraStore store;

  const CampaignDetailScreen({
    super.key,
    required this.campaignId,
    required this.store,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final campaign = store.campaignById(campaignId);
        if (campaign == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Campaign')),
            body: const Center(child: Text('Campaign not found.')),
          );
        }

        final cs = Theme.of(context).colorScheme;
        final raised = store.raisedForCampaign(campaign.id);
        final ratio =
            campaign.goalAmount <= 0 ? 0.0 : (raised / campaign.goalAmount);
        final donations = store.donationsForCampaign(campaign.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(campaign.title),
            actions: [
              IconButton(
                tooltip: 'Edit',
                onPressed: () => showCampaignFormSheet(
                  context,
                  store: store,
                  existing: campaign,
                ),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete',
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete campaign?'),
                      content: Text(
                        'Remove "${campaign.title}"? Existing donations will remain in the ledger under General Fund.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: cs.error,
                          ),
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await store.deleteCampaign(campaign.id);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: campaign.category.color
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              campaign.category.icon,
                              color: campaign.category.color,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  campaign.category.label,
                                  style: TextStyle(
                                    color: campaign.category.color,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  'Status: ${campaign.status.label}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: cs.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            Formatters.percent(ratio),
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: campaign.category.color,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: ratio.clamp(0.0, 1.0),
                          minHeight: 12,
                          backgroundColor:
                              campaign.category.color.withValues(alpha: 0.14),
                          valueColor: AlwaysStoppedAnimation(
                            campaign.category.color,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Raised',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: cs.onSurfaceVariant),
                              ),
                              Text(
                                store.formatAmount(raised),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Goal',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: cs.onSurfaceVariant),
                              ),
                              Text(
                                store.formatAmount(campaign.goalAmount),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (campaign.description.isNotEmpty) ...[
                        const Divider(height: 24),
                        Text(
                          campaign.description,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_month_outlined,
                            size: 15,
                            color: cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${Formatters.date(campaign.startDate)} → ${Formatters.date(campaign.endDate)}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Donations (${donations.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              if (donations.isEmpty)
                EmptyState(
                  icon: Icons.volunteer_activism_outlined,
                  title: 'No donations yet',
                  subtitle: 'Record the first contribution to this campaign.',
                  actionLabel: 'Add Donation',
                  onAction: () => showAddDonationSheet(
                    context,
                    store: store,
                    presetCampaignId: campaign.id,
                  ),
                )
              else
                ...donations.map(
                  (d) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DonationTile(
                      donation: d,
                      store: store,
                      onTap: () => showReceiptSheet(
                        context,
                        donation: d,
                        store: store,
                        onEdit: () => showAddDonationSheet(
                          context,
                          store: store,
                          existing: d,
                        ),
                        onDelete: () => store.deleteDonation(d.id),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showAddDonationSheet(
              context,
              store: store,
              presetCampaignId: campaign.id,
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Gift'),
          ),
        );
      },
    );
  }
}
