import 'package:material_ui/material_ui.dart';

import '../models/campaign.dart';
import '../models/donation_post.dart';
import '../models/donation_request.dart';
import '../state/donara_store.dart';
import '../utils/formatters.dart';
import '../widgets/request_connect_sheet.dart';
import 'donor_detail_screen.dart';
import 'welcome_screen.dart';

enum _SearchTab {
  all('All'),
  guides('Guides'),
  requests('Requests'),
  donations('Donations'),
  categories('Categories'),
  members('Members');

  const _SearchTab(this.label);
  final String label;
}

enum _DateRangeFilter {
  any('Any Time'),
  today('Today'),
  last7Days('Last 7 Days'),
  last30Days('Last 30 Days'),
  custom('Specific Date');

  const _DateRangeFilter(this.label);
  final String label;
}

enum _AvailabilityFilter {
  all('All Statuses'),
  availableOnly('Available Only'),
  claimed('Claimed'),
  completed('Completed');

  const _AvailabilityFilter(this.label);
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
  _SearchTab _tab = _SearchTab.all;

  // Advanced donation filters
  CampaignCategory? _categoryFilter;
  String _locationFilter = '';
  _DateRangeFilter _dateFilter = _DateRangeFilter.any;
  DateTime? _customDate;
  _AvailabilityFilter _availabilityFilter = _AvailabilityFilter.all;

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

  int get _activeFilterCount {
    int count = 0;
    if (_categoryFilter != null) count++;
    if (_locationFilter.trim().isNotEmpty) count++;
    if (_dateFilter != _DateRangeFilter.any) count++;
    if (_availabilityFilter != _AvailabilityFilter.all) count++;
    return count;
  }

  void _clearAllFilters() {
    setState(() {
      _categoryFilter = null;
      _locationFilter = '';
      _dateFilter = _DateRangeFilter.any;
      _customDate = null;
      _availabilityFilter = _AvailabilityFilter.all;
    });
  }

  bool _matchQuery(String text) {
    if (_query.isEmpty) return true;
    return text.toLowerCase().contains(_query);
  }

  bool _matchLocation(String location) {
    if (_locationFilter.trim().isEmpty) return true;
    return location
        .toLowerCase()
        .contains(_locationFilter.trim().toLowerCase());
  }

  bool _matchDate(DateTime date) {
    final now = DateTime.now();
    switch (_dateFilter) {
      case _DateRangeFilter.any:
        return true;
      case _DateRangeFilter.today:
        return date.year == now.year &&
            date.month == now.month &&
            date.day == now.day;
      case _DateRangeFilter.last7Days:
        return now.difference(date).inDays <= 7;
      case _DateRangeFilter.last30Days:
        return now.difference(date).inDays <= 30;
      case _DateRangeFilter.custom:
        if (_customDate == null) return true;
        return date.year == _customDate!.year &&
            date.month == _customDate!.month &&
            date.day == _customDate!.day;
    }
  }

  bool _matchPostAvailability(PostStatus status) {
    switch (_availabilityFilter) {
      case _AvailabilityFilter.all:
        return true;
      case _AvailabilityFilter.availableOnly:
        return status == PostStatus.available;
      case _AvailabilityFilter.claimed:
        return status == PostStatus.claimed;
      case _AvailabilityFilter.completed:
        return status == PostStatus.completed;
    }
  }

  bool _matchRequestAvailability(RequestStatus status) {
    switch (_availabilityFilter) {
      case _AvailabilityFilter.all:
        return true;
      case _AvailabilityFilter.availableOnly:
        return status == RequestStatus.open;
      case _AvailabilityFilter.claimed:
        return status == RequestStatus.inReview ||
            status == RequestStatus.accepted;
      case _AvailabilityFilter.completed:
        return status == RequestStatus.fulfilled;
    }
  }

  List<String> _knownLocations() {
    final set = <String>{};
    for (final p in widget.store.donationPosts) {
      final loc = p.location.trim();
      if (loc.isNotEmpty) set.add(loc.split(',').last.trim());
    }
    for (final r in widget.store.requests) {
      final loc = r.location.trim();
      if (loc.isNotEmpty) set.add(loc.split(',').last.trim());
    }
    for (final d in widget.store.donors) {
      final loc = d.address.trim();
      if (loc.isNotEmpty) set.add(loc.split(',').last.trim());
    }
    return set.take(6).toList();
  }

  Future<void> _openFilterSheet() async {
    CampaignCategory? tempCategory = _categoryFilter;
    String tempLocation = _locationFilter;
    _DateRangeFilter tempDate = _dateFilter;
    DateTime? tempCustomDate = _customDate;
    _AvailabilityFilter tempAvailability = _availabilityFilter;
    final locationCtrl = TextEditingController(text: _locationFilter);
    final locations = _knownLocations();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(
                        'Filter Donations',
                        style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          locationCtrl.clear();
                          setSheetState(() {
                            tempCategory = null;
                            tempLocation = '';
                            tempDate = _DateRangeFilter.any;
                            tempCustomDate = null;
                            tempAvailability = _AvailabilityFilter.all;
                          });
                        },
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 1. Category
                  Text(
                    'Category',
                    style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: tempCategory == null,
                        onSelected: (_) =>
                            setSheetState(() => tempCategory = null),
                      ),
                      ...CampaignCategory.values.map(
                        (cat) => ChoiceChip(
                          avatar: Icon(cat.icon, size: 16, color: cat.color),
                          label: Text(cat.label),
                          selected: tempCategory == cat,
                          onSelected: (_) =>
                              setSheetState(() => tempCategory = cat),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 2. Location
                  Text(
                    'Location',
                    style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: locationCtrl,
                    decoration: const InputDecoration(
                      hintText: 'City, neighborhood, or landmark',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    onChanged: (val) => tempLocation = val,
                  ),
                  if (locations.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: locations
                          .map(
                            (city) => ActionChip(
                              label: Text(city),
                              onPressed: () {
                                locationCtrl.text = city;
                                setSheetState(() => tempLocation = city);
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // 3. Date
                  Text(
                    'Date',
                    style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _DateRangeFilter.values.map((df) {
                      final label =
                          df == _DateRangeFilter.custom && tempCustomDate != null
                              ? Formatters.shortDate(tempCustomDate!)
                              : df.label;
                      return ChoiceChip(
                        label: Text(label),
                        selected: tempDate == df,
                        onSelected: (_) async {
                          if (df == _DateRangeFilter.custom) {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: tempCustomDate ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2035),
                            );
                            if (picked != null) {
                              setSheetState(() {
                                tempDate = _DateRangeFilter.custom;
                                tempCustomDate = picked;
                              });
                            }
                          } else {
                            setSheetState(() {
                              tempDate = df;
                              tempCustomDate = null;
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // 4. Availability
                  Text(
                    'Availability',
                    style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _AvailabilityFilter.values.map((af) {
                      return ChoiceChip(
                        label: Text(af.label),
                        selected: tempAvailability == af,
                        onSelected: (_) =>
                            setSheetState(() => tempAvailability = af),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  FilledButton.icon(
                    onPressed: () {
                      setState(() {
                        _categoryFilter = tempCategory;
                        _locationFilter = tempLocation;
                        _dateFilter = tempDate;
                        _customDate = tempCustomDate;
                        _availabilityFilter = tempAvailability;
                      });
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Apply Filters'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    locationCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final store = widget.store;

    final guides = (_tab == _SearchTab.all || _tab == _SearchTab.guides) &&
            _activeFilterCount == 0
        ? _donationGuides
            .where((g) => _matchQuery('${g.title} ${g.subtitle} guide help'))
            .toList()
        : const <_GuideItem>[];

    final categories =
        (_tab == _SearchTab.all || _tab == _SearchTab.categories)
            ? CampaignCategory.values
                .where((c) =>
                    (_categoryFilter == null || c == _categoryFilter) &&
                    _matchQuery('${c.label} category'))
                .toList()
            : const <CampaignCategory>[];

    final requests = (_tab == _SearchTab.all || _tab == _SearchTab.requests)
        ? store.requests
            .where((r) =>
                (_categoryFilter == null || r.category == _categoryFilter) &&
                _matchLocation(r.location) &&
                _matchDate(r.createdAt) &&
                _matchRequestAvailability(r.status) &&
                _matchQuery(
                  '${r.title} ${r.requesterName} ${r.category.label} ${r.location} ${r.description} ${r.quantityNeeded} ${r.urgency.label}',
                ))
            .toList()
        : [];

    final posts = (_tab == _SearchTab.all || _tab == _SearchTab.donations)
        ? store.donationPosts
            .where((p) =>
                (_categoryFilter == null || p.category == _categoryFilter) &&
                _matchLocation(p.location) &&
                _matchDate(p.createdAt) &&
                _matchPostAvailability(p.status) &&
                _matchQuery(
                  '${p.title} ${p.donorName} ${p.category.label} ${p.location} ${p.description} ${p.quantity} ${p.condition.label}',
                ))
            .toList()
        : <DonationPost>[];

    final members = (_tab == _SearchTab.all || _tab == _SearchTab.members) &&
            _categoryFilter == null &&
            _dateFilter == _DateRangeFilter.any &&
            _availabilityFilter == _AvailabilityFilter.all
        ? store.donors
            .where((d) =>
                _matchLocation(d.address) &&
                _matchQuery(
                  '${d.name} ${d.email} ${d.phone} ${d.address} ${d.tier.label}',
                ))
            .toList()
        : [];

    final totalResults = guides.length +
        categories.length +
        requests.length +
        posts.length +
        members.length;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 4),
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
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Badge(
              isLabelVisible: _activeFilterCount > 0,
              label: Text('$_activeFilterCount'),
              child: IconButton.filledTonal(
                tooltip: 'Filters',
                onPressed: _openFilterSheet,
                icon: const Icon(Icons.tune_rounded),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Section tab chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: Row(
              children: _SearchTab.values.map((t) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(t.label),
                    selected: _tab == t,
                    onSelected: (_) => setState(() => _tab = t),
                  ),
                );
              }).toList(),
            ),
          ),

          // Active advanced filter pills
          if (_activeFilterCount > 0)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  if (_categoryFilter != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: InputChip(
                        avatar: Icon(
                          _categoryFilter!.icon,
                          size: 16,
                          color: _categoryFilter!.color,
                        ),
                        label: Text(_categoryFilter!.label),
                        onDeleted: () => setState(() => _categoryFilter = null),
                      ),
                    ),
                  if (_locationFilter.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: InputChip(
                        avatar: const Icon(Icons.location_on_outlined, size: 16),
                        label: Text(_locationFilter.trim()),
                        onDeleted: () => setState(() => _locationFilter = ''),
                      ),
                    ),
                  if (_dateFilter != _DateRangeFilter.any)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: InputChip(
                        avatar:
                            const Icon(Icons.calendar_today_outlined, size: 15),
                        label: Text(
                          _dateFilter == _DateRangeFilter.custom &&
                                  _customDate != null
                              ? Formatters.shortDate(_customDate!)
                              : _dateFilter.label,
                        ),
                        onDeleted: () => setState(() {
                          _dateFilter = _DateRangeFilter.any;
                          _customDate = null;
                        }),
                      ),
                    ),
                  if (_availabilityFilter != _AvailabilityFilter.all)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: InputChip(
                        avatar:
                            const Icon(Icons.check_circle_outline, size: 16),
                        label: Text(_availabilityFilter.label),
                        onDeleted: () => setState(
                          () => _availabilityFilter = _AvailabilityFilter.all,
                        ),
                      ),
                    ),
                  TextButton(
                    onPressed: _clearAllFilters,
                    child: const Text('Clear all'),
                  ),
                ],
              ),
            ),

          // Quick keyword suggestions when empty
          if (_query.isEmpty && _activeFilterCount == 0)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: ['Food', 'Books', 'Urgent', 'Guide', 'Chennai']
                    .map(
                      (word) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          avatar:
                              const Icon(Icons.trending_up_rounded, size: 15),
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
                            'No matching results',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Try adjusting your search query or clearing active filters.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: cs.onSurfaceVariant),
                          ),
                          if (_activeFilterCount > 0) ...[
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: _clearAllFilters,
                              child: const Text('Clear Filters'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    children: [
                      if (guides.isNotEmpty) ...[
                        _SectionHeader('Donation Guides', guides.length),
                        ...guides.map(
                          (g) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      g.color.withValues(alpha: 0.14),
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
                      if (posts.isNotEmpty) ...[
                        _SectionHeader('Donation Posts', posts.length),
                        ...posts.map(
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
                                  '${p.quantity} • ${p.location} • ${Formatters.shortDate(p.createdAt)}',
                                ),
                                trailing: TextButton(
                                  onPressed: () {
                                    final next =
                                        p.status == PostStatus.available
                                            ? PostStatus.claimed
                                            : PostStatus.available;
                                    store.updateDonationPostStatus(p.id, next);
                                    setState(() {});
                                  },
                                  child: Text(
                                    p.status == PostStatus.available
                                        ? 'Claim'
                                        : p.status.label,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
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
                                  '${r.quantityNeeded} • ${r.location} • ${Formatters.shortDate(r.createdAt)}',
                                ),
                                onTap: () => showRequestConnectSheet(
                                  context,
                                  requestId: r.id,
                                  store: store,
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
