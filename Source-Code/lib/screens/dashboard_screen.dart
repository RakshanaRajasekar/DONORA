import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/campaign.dart';
import '../models/donation_post.dart';
import '../models/donation_request.dart';
import '../state/auth_store.dart';
import '../state/donara_store.dart';
import '../utils/formatters.dart';
import '../widgets/campaign_progress_card.dart';
import '../widgets/donara_logo.dart';
import '../widgets/donation_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/receipt_sheet.dart';
import '../widgets/stat_card.dart';
import 'add_donation_sheet.dart';
import 'campaign_detail_screen.dart';
import 'campaigns_screen.dart';
import 'post_donation_screen.dart';
import 'project_details_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  final DonaraStore store;
  final AuthStore? authStore;
  final void Function(int tabIndex) onNavigateTab;

  const DashboardScreen({
    super.key,
    required this.store,
    required this.onNavigateTab,
    this.authStore,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  CampaignCategory? _selectedCategory;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matchesQuery(String text) {
    if (_query.isEmpty) return true;
    return text.toLowerCase().contains(_query);
  }

  void _openPostDonationScreen() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PostDonationScreen(
          store: widget.store,
          defaultDonorName: widget.authStore?.currentUser?.fullName ?? '',
        ),
      ),
    );
  }

  void _openAddRequestSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddRequestSheet(
        store: widget.store,
        defaultRequester: widget.authStore?.currentUser?.fullName ?? '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final store = widget.store;
    final userName = widget.authStore?.currentUser?.fullName.split(' ').first;

    // Filtered item donation posts
    final filteredPosts = store.donationPosts.where((p) {
      if (_selectedCategory != null && p.category != _selectedCategory) {
        return false;
      }
      return _matchesQuery(
        '${p.title} ${p.donorName} ${p.category.label} ${p.location} ${p.description} ${p.quantity}',
      );
    }).take(4).toList();

    // Filtered donation requests
    final filteredRequests = store.requests.where((r) {
      if (_selectedCategory != null && r.category != _selectedCategory) {
        return false;
      }
      return _matchesQuery(
        '${r.title} ${r.requesterName} ${r.category.label} ${r.location} ${r.description}',
      );
    }).take(4).toList();

    // Filtered recent donations
    final filteredDonations = store.donations.where((d) {
      final donorName = store.donorById(d.donorId)?.name ?? '';
      final campaign = store.campaignById(d.campaignId);
      if (_selectedCategory != null && campaign?.category != _selectedCategory) {
        return false;
      }
      return _matchesQuery(
        '$donorName ${campaign?.title ?? ''} ${d.receiptNumber} ${d.paymentMethod.label}',
      );
    }).take(5).toList();

    // Filtered active campaigns
    final filteredCampaigns = store.campaigns.where((c) {
      if (c.status != CampaignStatus.active) return false;
      if (_selectedCategory != null && c.category != _selectedCategory) {
        return false;
      }
      return _matchesQuery('${c.title} ${c.category.label} ${c.description}');
    }).take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            DonaraLogo(size: 34, showGlow: false),
            SizedBox(width: 10),
            Text('Donara'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Project Details',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => ProjectDetailsScreen(store: store),
                ),
              );
            },
            icon: const Icon(Icons.info_outline_rounded),
          ),
          IconButton(
            tooltip: 'Post Donation Item',
            onPressed: _openPostDonationScreen,
            icon: const Icon(Icons.add_a_photo_outlined),
          ),
          IconButton(
            tooltip: 'Request Donation',
            onPressed: _openAddRequestSheet,
            icon: const Icon(Icons.add_box_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(
                    store: store,
                    authStore: widget.authStore,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
        children: [
          // Greeting
          if (userName != null && userName.isNotEmpty) ...[
            Text(
              'Welcome back, $userName',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
          ],

          // Search Bar
          TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Search donations, requests, categories...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
          ),
          const SizedBox(height: 16),

          // Hero Summary Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [cs.primary, const Color(0xFF115E59)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: cs.primary.withValues(alpha: 0.24),
                  blurRadius: 14,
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
                        fontSize: 12.5,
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
                        '${store.openRequestCount} open requests',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Total Raised',
                  style: TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
                const SizedBox(height: 2),
                Text(
                  store.formatAmount(store.totalCollected),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: cs.primary,
                          padding: const EdgeInsets.symmetric(vertical: 11),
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
                            color: Colors.white.withValues(alpha: 0.55),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                        onPressed: _openAddRequestSheet,
                        icon: const Icon(Icons.handshake_outlined, size: 18),
                        label: const Text('Request Help'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Quick KPI Strip
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'This Month',
                  value: store.formatCompact(store.thisMonthTotal),
                  subtitle: '${store.completedDonationCount} gifts',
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
          const SizedBox(height: 20),

          // Donation Categories Carousel
          Row(
            children: [
              Text(
                'Donation Categories',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const Spacer(),
              if (_selectedCategory != null)
                TextButton(
                  onPressed: () => setState(() => _selectedCategory = null),
                  child: const Text('Clear'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 92,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _CategoryTile(
                  icon: Icons.grid_view_rounded,
                  label: 'All',
                  color: cs.primary,
                  selected: _selectedCategory == null,
                  onTap: () => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 10),
                ...CampaignCategory.values.map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: _CategoryTile(
                      icon: category.icon,
                      label: category.label,
                      color: category.color,
                      selected: _selectedCategory == category,
                      onTap: () {
                        setState(() {
                          _selectedCategory =
                              _selectedCategory == category ? null : category;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Community Item Donation Posts Section
          Row(
            children: [
              Text(
                'Posted Donations',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _openPostDonationScreen,
                icon: const Icon(Icons.add_a_photo_outlined, size: 17),
                label: const Text('Post Item'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (filteredPosts.isEmpty)
            EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No item posts yet',
              subtitle: 'Share photos, quantities, and pickup location.',
              actionLabel: 'Post Donation',
              onAction: _openPostDonationScreen,
            )
          else
            ...filteredPosts.map(
              (post) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _DonationPostCard(
                  post: post,
                  onToggleStatus: () {
                    final next = post.status == PostStatus.available
                        ? PostStatus.claimed
                        : PostStatus.available;
                    store.updateDonationPostStatus(post.id, next);
                  },
                ),
              ),
            ),
          const SizedBox(height: 14),

          // Donation Requests Section
          Row(
            children: [
              Text(
                'Donation Requests',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _openAddRequestSheet,
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('New'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (filteredRequests.isEmpty)
            EmptyState(
              icon: Icons.handshake_outlined,
              title: 'No matching requests',
              subtitle: _query.isEmpty && _selectedCategory == null
                  ? 'Post a donation request to notify the community.'
                  : 'Try another search term or category.',
              actionLabel: 'Request Donation',
              onAction: _openAddRequestSheet,
            )
          else
            ...filteredRequests.map(
              (req) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _DonationRequestCard(
                  request: req,
                  onToggleFulfilled: () {
                    final next = req.status == RequestStatus.fulfilled
                        ? RequestStatus.open
                        : RequestStatus.fulfilled;
                    store.updateRequestStatus(req.id, next);
                  },
                ),
              ),
            ),
          const SizedBox(height: 14),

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
                onPressed: () => widget.onNavigateTab(2),
                child: const Text('View ledger'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (filteredDonations.isEmpty)
            EmptyState(
              icon: Icons.volunteer_activism_outlined,
              title: 'No matching donations',
              subtitle: 'Record a gift or clear your active filter.',
              actionLabel: 'Record Gift',
              onAction: () => showAddDonationSheet(context, store: store),
            )
          else
            ...filteredDonations.map(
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
          const SizedBox(height: 14),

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
                onPressed: () => widget.onNavigateTab(1),
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (filteredCampaigns.isEmpty)
            EmptyState(
              icon: Icons.campaign_outlined,
              title: 'No matching campaigns',
              subtitle: 'Create a campaign or clear your filter.',
              actionLabel: 'New Campaign',
              onAction: () => showCampaignFormSheet(context, store: store),
            )
          else
            ...filteredCampaigns.map(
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
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: selected ? color : Theme.of(context).cardTheme.color,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 96,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? color : cs.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.22)
                      : color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: selected ? Colors.white : color,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : cs.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonationPostCard extends StatelessWidget {
  final DonationPost post;
  final VoidCallback onToggleStatus;

  const _DonationPostCard({
    required this.post,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasPhoto = post.photoPaths.isNotEmpty;
    final claimed = post.status == PostStatus.claimed;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: hasPhoto
                  ? Image.file(
                      File(post.photoPaths.first),
                      width: 78,
                      height: 78,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _PostIconPlaceholder(post),
                    )
                  : _PostIconPlaceholder(post),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          post.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: post.status.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          post.status.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: post.status.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${post.category.label} • ${post.condition.label} • ${post.quantity}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: post.category.color,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  if (post.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      post.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          post.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onPressed: onToggleStatus,
                        child: Text(claimed ? 'Make Available' : 'Claim'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostIconPlaceholder extends StatelessWidget {
  final DonationPost post;
  const _PostIconPlaceholder(this.post);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 78,
      height: 78,
      color: post.category.color.withValues(alpha: 0.14),
      child: Icon(
        post.category.icon,
        size: 32,
        color: post.category.color,
      ),
    );
  }
}

class _DonationRequestCard extends StatelessWidget {
  final DonationRequest request;
  final VoidCallback onToggleFulfilled;

  const _DonationRequestCard({
    required this.request,
    required this.onToggleFulfilled,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fulfilled = request.status == RequestStatus.fulfilled;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: request.category.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    request.category.icon,
                    size: 18,
                    color: request.category.color,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              decoration: fulfilled
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                      ),
                      Text(
                        request.requesterName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: request.urgency.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    request.urgency.label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: request.urgency.color,
                    ),
                  ),
                ),
              ],
            ),
            if (request.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                request.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                if (request.quantityNeeded.isNotEmpty) ...[
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 14,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      request.quantityNeeded,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                if (request.location.isNotEmpty) ...[
                  Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Text(
                      request.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                    ),
                  ),
                ] else
                  const Spacer(),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor:
                        fulfilled ? cs.onSurfaceVariant : const Color(0xFF15803D),
                  ),
                  onPressed: onToggleFulfilled,
                  icon: Icon(
                    fulfilled
                        ? Icons.replay_rounded
                        : Icons.check_circle_outline_rounded,
                    size: 16,
                  ),
                  label: Text(fulfilled ? 'Reopen' : 'Fulfill'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AddRequestSheet extends StatefulWidget {
  final DonaraStore store;
  final String defaultRequester;

  const _AddRequestSheet({
    required this.store,
    this.defaultRequester = '',
  });

  @override
  State<_AddRequestSheet> createState() => _AddRequestSheetState();
}

class _AddRequestSheetState extends State<_AddRequestSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  late final TextEditingController _requesterCtrl;
  final _qtyCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  CampaignCategory _category = CampaignCategory.food;
  RequestUrgency _urgency = RequestUrgency.medium;

  @override
  void initState() {
    super.initState();
    _requesterCtrl = TextEditingController(text: widget.defaultRequester);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _requesterCtrl.dispose();
    _qtyCtrl.dispose();
    _locationCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.store.addRequest(
      DonationRequest(
        id: Formatters.generateId('req'),
        title: _titleCtrl.text.trim(),
        requesterName: _requesterCtrl.text.trim(),
        category: _category,
        quantityNeeded: _qtyCtrl.text.trim(),
        location: _locationCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        urgency: _urgency,
        createdAt: DateTime.now(),
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Post Donation Request',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Item / Need Title',
                  hintText: 'e.g. Dry Ration Kits',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _requesterCtrl,
                decoration: const InputDecoration(
                  labelText: 'Requester / Organization',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter requester name'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<CampaignCategory>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: CampaignCategory.values
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(
                                c.label,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<RequestUrgency>(
                      initialValue: _urgency,
                      decoration: const InputDecoration(labelText: 'Urgency'),
                      items: RequestUrgency.values
                          .map(
                            (u) => DropdownMenuItem(
                              value: u,
                              child: Text(u.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _urgency = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _qtyCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                        hintText: '20 kits',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _locationCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Location',
                        hintText: 'City / Area',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Details',
                  hintText: 'Explain who this helps and drop-off instructions',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text('Submit Request'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
