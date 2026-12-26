import 'package:material_ui/material_ui.dart';

import '../models/campaign.dart';
import '../state/donara_store.dart';
import '../widgets/campaign_progress_card.dart';
import '../widgets/donation_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/receipt_sheet.dart';
import '../widgets/stat_card.dart';
import 'add_donation_sheet.dart';
import 'campaign_detail_screen.dart';
import 'campaigns_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatelessWidget {
  final DonaraStore store;
  final void Function(int tabIndex) onNavigateTab;

  const DashboardScreen({
    super.key,
    required this.store,
    required this.onNavigateTab,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final activeCampaigns = store.campaigns
        .where((c) => c.status == CampaignStatus.active)
        .take(3)
        .toList();
    final recentDonations = store.donations.take(5).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.volunteer_activism_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Donara'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(store: store),
                ),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          // Hero summary card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [cs.primary, const Color(0xFF115E59)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: cs.primary.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      store.settings.organizationName,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '${store.activeCampaignCount} active',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Total Raised',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  store.formatAmount(store.totalCollected),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: cs.primary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () =>
                            showAddDonationSheet(context, store: store),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Record Gift'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () =>
                            showCampaignFormSheet(context, store: store),
                        icon: const Icon(Icons.campaign_outlined, size: 18),
                        label: const Text('New Campaign'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // KPI Grid
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'This Month',
                  value: store.formatCompact(store.thisMonthTotal),
                  subtitle: '${store.completedDonationCount} total gifts',
                  icon: Icons.calendar_today_rounded,
                  color: const Color(0xFF0F766E),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Donors',
                  value: '${store.donors.length}',
                  subtitle: 'Avg ${store.formatCompact(store.averageDonation)}',
                  icon: Icons.people_outline_rounded,
                  color: const Color(0xFF2563EB),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Pending',
                  value: store.formatCompact(store.totalPending),
                  subtitle: 'Awaiting clearance',
                  icon: Icons.hourglass_bottom_rounded,
                  color: const Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Campaigns',
                  value: '${store.campaigns.length}',
                  subtitle: '${store.activeCampaignCount} running now',
                  icon: Icons.flag_outlined,
                  color: const Color(0xFF7C3AED),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Active Campaigns Section
          Row(
            children: [
              Text(
                'Active Campaigns',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => onNavigateTab(1),
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (activeCampaigns.isEmpty)
            EmptyState(
              icon: Icons.campaign_outlined,
              title: 'No active campaigns',
              subtitle: 'Launch a campaign to start tracking fundraising goals.',
              actionLabel: 'Create Campaign',
              onAction: () => showCampaignFormSheet(context, store: store),
            )
          else
            ...activeCampaigns.map(
              (campaign) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CampaignProgressCard(
                  campaign: campaign,
                  store: store,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => CampaignDetailScreen(
                          campaignId: campaign.id,
                          store: store,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          const SizedBox(height: 12),

          // Recent Donations Section
          Row(
            children: [
              Text(
                'Recent Donations',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => onNavigateTab(2),
                child: const Text('View ledger'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (recentDonations.isEmpty)
            EmptyState(
              icon: Icons.volunteer_activism_outlined,
              title: 'No donations recorded',
              subtitle: 'Tap "Record Gift" to add your first donation.',
              actionLabel: 'Record Gift',
              onAction: () => showAddDonationSheet(context, store: store),
            )
          else
            ...recentDonations.map(
              (donation) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DonationTile(
                  donation: donation,
                  store: store,
                  onTap: () => showReceiptSheet(
                    context,
                    donation: donation,
                    store: store,
                    onEdit: () => showAddDonationSheet(
                      context,
                      store: store,
                      existing: donation,
                    ),
                    onDelete: () async {
                      await store.deleteDonation(donation.id);
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
