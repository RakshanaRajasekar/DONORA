import 'package:material_ui/material_ui.dart';

import '../models/campaign.dart';
import '../models/donation_post.dart';
import '../state/donara_store.dart';
import 'donor_detail_screen.dart';
import 'welcome_screen.dart';

enum _SearchFilter {
  all('All'),
  guides('Guides'),
  requests('Requests'),
  donations('Available'),
  categories('Categories'),
  members('Members');

  const _SearchFilter(this.label);
  final String label;
}

class _GuideItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _GuideItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

const List<_GuideItem> _donationGuides = [
  _GuideItem(
    title: 'How to Donate Items',
    subtitle: 'Categories, packing tips, drop-off, pickup, and official receipts.',
    icon: Icons.volunteer_activism_outlined,
    color: Color(0xFF0F766E),
  ),
  _GuideItem(
    title: 'How to Request a Donation',
    subtitle: '4-step guide to submit verified needs for families or shelters.',
    icon: Icons.handshake_outlined,
    color: Color(0xFF2563EB),
  ),
  _GuideItem(
    title: 'How to Help Your Community',
    subtitle: 'Start local drives, volunteer for pickups, and share urgent needs.',
    icon: Icons.groups_outlined,
    color: Color(0xFFD97706),
  ),
  _GuideItem(
    title: 'Food & Medicine Safety Tips',
    subtitle: 'Check expiry dates, seal containers, and label boxes by category.',
    icon: Icons.verified_user_outlined,
    color: Color(0xFFDC2626),
  ),
];

class GlobalSearchScreen extends StatefulWidget {
  final DonaraStore store;
  final String initialQuery;
  final ValueChanged<CampaignCategory>? onSelectCategory;

  const GlobalSearchScreen({
    super.key,
    required this.store,
    this.initialQuery = '',
    this.onSelectCategory,
  });

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  late final TextEditingController _ctrl;
  String _query = '';
  _SearchFilter _filter = _SearchFilter.all;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialQuery);
    _query = widget.initialQuery.trim().toLowerCase();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  bool _match(String text) {
    if (_query.isEmpty) return true;
    return text.toLowerCase().contains(_query);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final store = widget.store;

    final guides = (_filter == _SearchFilter.all ||
            _filter == _SearchFilter.guides)
        ? _donationGuides
            .where((g) => _match('${g.title} ${g.subtitle} guide help'))
            .toList()
        : const <_GuideItem>[];

    final categories = (_filter == _SearchFilter.all ||
            _filter == _SearchFilter.categories)
        ? CampaignCategory.values
            .where((c) => _match('${c.label} category'))
            .toList()
        : const <CampaignCategory>[];

    final requests = (_filter == _SearchFilter.all ||
            _filter == _SearchFilter.requests)
        ? store.requests
            .where((r) => _match(
                  '${r.title} ${r.requesterName} ${r.category.label} ${r.location} ${r.description} ${r.quantityNeeded} ${r.urgency.label}',
                ))
            .toList()
        : [];

    final availablePosts = (_filter == _SearchFilter.all ||
            _filter == _SearchFilter.donations)
        ? store.donationPosts
            .where((p) =>
                p.status == PostStatus.available &&
                _match(
                  '${p.title} ${p.donorName} ${p.category.label} ${p.location} ${p.description} ${p.quantity} ${p.condition.label}',
                ))
            .toList()
        : <DonationPost>[];

    final members = (_filter == _SearchFilter.all ||
            _filter == _SearchFilter.members)
        ? store.donors
            .where((d) => _match(
                  '${d.name} ${d.email} ${d.phone} ${d.address} ${d.tier.label}',
                ))
            .toList()
        : [];

    final totalResults = guides.length +
        categories.length +
        requests.length +
        availablePosts.length +
        members.length;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: TextField(
            controller: _ctrl,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Search guides, requests, donations, members...',
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _ctrl.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: _SearchFilter.values.map((f) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(f.label),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                );
              }).toList(),
            ),
          ),

          // Quick keyword suggestions when empty
          if (_query.isEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: ['Food', 'Books', 'Urgent', 'Guide', 'Chennai']
                    .map(
                      (word) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          avatar: const Icon(Icons.trending_up_rounded, size: 15),
                          label: Text(word),
                          onPressed: () {
                            _ctrl.text = word;
                            setState(() => _query = word.toLowerCase());
                          },
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),

          Expanded(
            child: totalResults == 0
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 48,
                            color: cs.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No results found for "$_query"',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Try searching for Food, Books, Guides, or a member name.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    children: [
                      // Donation Guides
                      if (guides.isNotEmpty) ...[
                        _SectionHeader('Donation Guides', guides.length),
                        ...guides.map(
                          (g) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: g.color.withValues(alpha: 0.14),
                                  child: Icon(g.icon, color: g.color, size: 20),
                                ),
                                title: Text(
                                  g.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(g.subtitle),
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (ctx) => WelcomeScreen(
                                        onGetStarted: () => Navigator.pop(ctx),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],

                      // Categories
                      if (categories.isNotEmpty) ...[
                        _SectionHeader('Categories', categories.length),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: categories.map((c) {
                            return ActionChip(
                              avatar: Icon(c.icon, size: 17, color: c.color),
                              label: Text(c.label),
                              onPressed: () {
                                widget.onSelectCategory?.call(c);
                                Navigator.pop(context);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Available Donations (Item Posts)
                      if (availablePosts.isNotEmpty) ...[
                        _SectionHeader(
                          'Available Donations',
                          availablePosts.length,
                        ),
                        ...availablePosts.map(
                          (p) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      p.category.color.withValues(alpha: 0.14),
                                  child: Icon(
                                    p.category.icon,
                                    color: p.category.color,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  p.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  '${p.quantity} • ${p.location} • by ${p.donorName}',
                                ),
                                trailing: TextButton(
                                  onPressed: () {
                                    store.updateDonationPostStatus(
                                      p.id,
                                      PostStatus.claimed,
                                    );
                                    setState(() {});
                                  },
                                  child: const Text('Claim'),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],

                      // Donation Requests
                      if (requests.isNotEmpty) ...[
                        _SectionHeader('Donation Requests', requests.length),
                        ...requests.map(
                          (r) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      r.urgency.color.withValues(alpha: 0.14),
                                  child: Icon(
                                    r.category.icon,
                                    color: r.urgency.color,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  r.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  '${r.quantityNeeded} • ${r.location} • ${r.requesterName}',
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        r.urgency.color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    r.urgency.label,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: r.urgency.color,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],

                      // Community Members
                      if (members.isNotEmpty) ...[
                        _SectionHeader('Community Members', members.length),
                        ...members.map(
                          (d) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: cs.primaryContainer,
                                  child: Text(
                                    d.initials,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: cs.primary,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  d.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  '${d.tier.label} • ${d.address.isNotEmpty ? d.address : d.email}',
                                ),
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (_) => DonorDetailScreen(
                                        donorId: d.id,
                                        store: store,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  const _SectionHeader(this.title, this.count);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Row(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(width: 6),
          Text(
            '($count)',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
