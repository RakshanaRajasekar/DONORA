import 'package:material_ui/material_ui.dart';

import '../models/donation_request.dart';
import '../state/auth_store.dart';
import '../state/donara_store.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import 'request_donation_screen.dart';

class CommunityRequestsScreen extends StatefulWidget {
  final DonaraStore store;
  final AuthStore? authStore;

  const CommunityRequestsScreen({
    super.key,
    required this.store,
    this.authStore,
  });

  @override
  State<CommunityRequestsScreen> createState() =>
      _CommunityRequestsScreenState();
}

class _CommunityRequestsScreenState extends State<CommunityRequestsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  RequestStatus? _statusFilter;
  RequestUrgency? _urgencyFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openNewRequest() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RequestDonationScreen(
          store: widget.store,
          defaultRequester: widget.authStore?.currentUser?.fullName ?? '',
        ),
      ),
    );
  }

  void _openDetailSheet(DonationRequest request) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _RequestDetailSheet(
        request: request,
        store: widget.store,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final requests = widget.store.requests.where((r) {
          if (_statusFilter != null && r.status != _statusFilter) return false;
          if (_urgencyFilter != null && r.urgency != _urgencyFilter) {
            return false;
          }
          if (_query.isNotEmpty) {
            final hay =
                '${r.title} ${r.requesterName} ${r.description} ${r.location} ${r.quantityNeeded} ${r.category.label} ${r.urgency.label}'
                    .toLowerCase();
            return hay.contains(_query);
          }
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Donation Requests'),
            actions: [
              IconButton(
                tooltip: 'New Request',
                onPressed: _openNewRequest,
                icon: const Icon(Icons.add_box_outlined),
              ),
            ],
          ),
          body: Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search requests, location, or requester...',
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
                  onChanged: (v) =>
                      setState(() => _query = v.trim().toLowerCase()),
                ),
              ),

              // Status & Urgency chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: _statusFilter == null && _urgencyFilter == null,
                      onSelected: (_) => setState(() {
                        _statusFilter = null;
                        _urgencyFilter = null;
                      }),
                    ),
                    const SizedBox(width: 8),
                    ...RequestStatus.values.map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(s.label),
                          selected: _statusFilter == s,
                          onSelected: (_) => setState(() {
                            _statusFilter = _statusFilter == s ? null : s;
                          }),
                        ),
                      ),
                    ),
                    ...RequestUrgency.values.map(
                      (u) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(u.label),
                          selected: _urgencyFilter == u,
                          selectedColor: u.color.withValues(alpha: 0.2),
                          onSelected: (_) => setState(() {
                            _urgencyFilter = _urgencyFilter == u ? null : u;
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Count line
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    Text(
                      '${requests.length} ${requests.length == 1 ? 'request' : 'requests'} • ${widget.store.openRequestCount} open',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),

              // Requests list
              Expanded(
                child: requests.isEmpty
                    ? EmptyState(
                        icon: Icons.handshake_outlined,
                        title: 'No matching requests',
                        subtitle:
                            'Try clearing your filters or submit a new community donation request.',
                        actionLabel: 'Submit Request',
                        onAction: _openNewRequest,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                        itemCount: requests.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (ctx, i) {
                          final req = requests[i];
                          return _CommunityRequestCard(
                            request: req,
                            onTap: () => _openDetailSheet(req),
                            onToggleFulfilled: () {
                              final next = req.status == RequestStatus.fulfilled
                                  ? RequestStatus.open
                                  : RequestStatus.fulfilled;
                              widget.store.updateRequestStatus(req.id, next);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openNewRequest,
            icon: const Icon(Icons.add_rounded),
            label: const Text('New Request'),
          ),
        );
      },
    );
  }
}

class _CommunityRequestCard extends StatelessWidget {
  final DonationRequest request;
  final VoidCallback onTap;
  final VoidCallback onToggleFulfilled;

  const _CommunityRequestCard({
    required this.request,
    required this.onTap,
    required this.onToggleFulfilled,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fulfilled = request.status == RequestStatus.fulfilled;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: request.category.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      request.category.icon,
                      color: request.category.color,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.title,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    decoration: fulfilled
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${request.requesterName} • ${request.category.label}',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _Pill(
                        label: request.urgency.label,
                        color: request.urgency.color,
                      ),
                      const SizedBox(height: 4),
                      _Pill(
                        label: request.status.label,
                        color: request.status.color,
                      ),
                    ],
                  ),
                ],
              ),
              if (request.description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  request.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.38,
                      ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  if (request.quantityNeeded.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 15,
                          color: cs.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          request.quantityNeeded,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  if (request.location.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 15,
                          color: cs.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          request.location,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        Formatters.shortDate(request.createdAt),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: onTap,
                    child: const Text('View Details'),
                  ),
                  const SizedBox(width: 6),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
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
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  const _Pill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _RequestDetailSheet extends StatelessWidget {
  final DonationRequest request;
  final DonaraStore store;

  const _RequestDetailSheet({
    required this.request,
    required this.store,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fulfilled = request.status == RequestStatus.fulfilled;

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
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: request.category.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      request.category.icon,
                      color: request.category.color,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.title,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                        Text(
                          request.requesterName,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _Pill(
                    label: request.category.label,
                    color: request.category.color,
                  ),
                  _Pill(
                    label: request.urgency.label,
                    color: request.urgency.color,
                  ),
                  _Pill(
                    label: request.status.label,
                    color: request.status.color,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Description',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                request.description.isNotEmpty
                    ? request.description
                    : 'No additional details provided.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.4,
                    ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.inventory_2_outlined,
                      label: 'Quantity Needed',
                      value: request.quantityNeeded.isNotEmpty
                          ? request.quantityNeeded
                          : 'Not specified',
                    ),
                    const SizedBox(height: 8),
                    _DetailRow(
                      icon: Icons.location_on_outlined,
                      label: 'Location',
                      value: request.location.isNotEmpty
                          ? request.location
                          : 'Not specified',
                    ),
                    const SizedBox(height: 8),
                    _DetailRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Posted On',
                      value: Formatters.date(request.createdAt),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () async {
                  final next = fulfilled
                      ? RequestStatus.open
                      : RequestStatus.fulfilled;
                  await store.updateRequestStatus(request.id, next);
                  if (context.mounted) Navigator.pop(context);
                },
                icon: Icon(
                  fulfilled
                      ? Icons.replay_rounded
                      : Icons.check_circle_outline_rounded,
                ),
                label: Text(
                  fulfilled ? 'Reopen Request' : 'Mark as Fulfilled',
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        await store.updateRequestStatus(
                          request.id,
                          RequestStatus.inReview,
                        );
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: const Text('Mark In Review'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: cs.error),
                      onPressed: () async {
                        await store.deleteRequest(request.id);
                        if (context.mounted) Navigator.pop(context);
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

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 17, color: cs.primary),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
