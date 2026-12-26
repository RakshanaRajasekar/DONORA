import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/campaign.dart';
import '../models/donation_post.dart';
import '../models/donor.dart';
import '../state/auth_store.dart';
import '../state/donara_store.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import 'chat_room_screen.dart';
import 'post_donation_screen.dart';

class DiscoverDonationsScreen extends StatefulWidget {
  final DonaraStore store;
  final AuthStore? authStore;

  const DiscoverDonationsScreen({
    super.key,
    required this.store,
    this.authStore,
  });

  @override
  State<DiscoverDonationsScreen> createState() =>
      _DiscoverDonationsScreenState();
}

class _DiscoverDonationsScreenState extends State<DiscoverDonationsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  CampaignCategory? _categoryFilter;
  bool _availableOnly = true;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Donor? _findDonorByName(String name) {
    final norm = name.trim().toLowerCase();
    for (final d in widget.store.donors) {
      if (d.name.trim().toLowerCase() == norm) return d;
    }
    return null;
  }

  void _openDetailSheet(DonationPost post) {
    final donor = _findDonorByName(post.donorName);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _DiscoveryDetailSheet(
        post: post,
        donor: donor,
        store: widget.store,
        authStore: widget.authStore,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final posts = widget.store.donationPosts.where((p) {
          if (_availableOnly && p.status != PostStatus.available) return false;
          if (_categoryFilter != null && p.category != _categoryFilter) {
            return false;
          }
          if (_query.isNotEmpty) {
            final hay =
                '${p.title} ${p.description} ${p.location} ${p.donorName} ${p.category.label} ${p.quantity} ${p.condition.label}'
                    .toLowerCase();
            return hay.contains(_query);
          }
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Discover Donations'),
            actions: [
              IconButton(
                tooltip: 'Post Donation',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => PostDonationScreen(
                        store: widget.store,
                        defaultDonorName:
                            widget.authStore?.currentUser?.fullName ?? '',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.add_a_photo_outlined),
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
                    hintText: 'Search items, locations, or donors...',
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

              // Filter chips row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('Available Only'),
                      selected: _availableOnly,
                      onSelected: (v) => setState(() => _availableOnly = v),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('All Categories'),
                      selected: _categoryFilter == null,
                      onSelected: (_) => setState(() => _categoryFilter = null),
                    ),
                    const SizedBox(width: 8),
                    ...CampaignCategory.values.map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: Icon(c.icon, size: 15, color: c.color),
                          label: Text(c.label),
                          selected: _categoryFilter == c,
                          onSelected: (_) => setState(() {
                            _categoryFilter =
                                _categoryFilter == c ? null : c;
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Result count
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    Text(
                      '${posts.length} ${posts.length == 1 ? 'donation' : 'donations'} found',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),

              // Feed
              Expanded(
                child: posts.isEmpty
                    ? EmptyState(
                        icon: Icons.explore_outlined,
                        title: 'No available donations match',
                        subtitle:
                            'Try clearing your filters or post a new item to share with the community.',
                        actionLabel: 'Post Donation',
                        onAction: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => PostDonationScreen(
                                store: widget.store,
                                defaultDonorName:
                                    widget.authStore?.currentUser?.fullName ??
                                        '',
                              ),
                            ),
                          );
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: posts.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (ctx, i) {
                          final post = posts[i];
                          final donor = _findDonorByName(post.donorName);
                          return _DiscoveryCard(
                            post: post,
                            donor: donor,
                            onTap: () => _openDetailSheet(post),
                            onToggleClaim: () {
                              final next = post.status == PostStatus.available
                                  ? PostStatus.claimed
                                  : PostStatus.available;
                              widget.store
                                  .updateDonationPostStatus(post.id, next);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => PostDonationScreen(
                    store: widget.store,
                    defaultDonorName:
                        widget.authStore?.currentUser?.fullName ?? '',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.add_a_photo_outlined),
            label: const Text('Post Item'),
          ),
        );
      },
    );
  }
}

class _DiscoveryCard extends StatelessWidget {
  final DonationPost post;
  final Donor? donor;
  final VoidCallback onTap;
  final VoidCallback onToggleClaim;

  const _DiscoveryCard({
    required this.post,
    required this.donor,
    required this.onTap,
    required this.onToggleClaim,
  });

  String get _initials {
    final parts = post.donorName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasPhoto = post.photoPaths.isNotEmpty;
    final isAvailable = post.status == PostStatus.available;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero image or styled category banner
            SizedBox(
              height: 168,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (hasPhoto)
                    Image.file(
                      File(post.photoPaths.first),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _BannerFallback(post),
                    )
                  else
                    _BannerFallback(post),
                  // Top badges
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.58),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            post.category.icon,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            post.category.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: post.status.color,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        post.status.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  if (post.photoPaths.length > 1)
                    Positioned(
                      bottom: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.photo_library_outlined,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${post.photoPaths.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      _MetaPill(
                        icon: Icons.inventory_2_outlined,
                        text: post.quantity,
                      ),
                      _MetaPill(
                        icon: Icons.verified_outlined,
                        text: post.condition.label,
                      ),
                      if (post.pickupAvailable)
                        const _MetaPill(
                          icon: Icons.local_shipping_outlined,
                          text: 'Pickup available',
                        ),
                    ],
                  ),
                  if (post.description.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      post.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.38,
                          ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: cs.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          post.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                      Text(
                        Formatters.shortDate(post.createdAt),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),

                  // Donor Details Row
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: cs.primaryContainer,
                        child: Text(
                          _initials,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: cs.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.donorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              donor != null
                                  ? '${donor!.tier.label}${donor!.phone.isNotEmpty ? ' • ${donor!.phone}' : ''}'
                                  : 'Community Donor',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.tonal(
                        style: FilledButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        onPressed: onToggleClaim,
                        child: Text(isAvailable ? 'Claim' : 'Reopen'),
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

class _BannerFallback extends StatelessWidget {
  final DonationPost post;
  const _BannerFallback(this.post);

  @override
  Widget build(BuildContext context) {
    final base = post.category.color;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            base.withValues(alpha: 0.85),
            base.withValues(alpha: 0.55),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
          child: Icon(
            post.category.icon,
            size: 52,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final IconData icon;
  final String text;
  const _MetaPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: cs.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _DiscoveryDetailSheet extends StatelessWidget {
  final DonationPost post;
  final Donor? donor;
  final DonaraStore store;
  final AuthStore? authStore;

  const _DiscoveryDetailSheet({
    required this.post,
    required this.donor,
    required this.store,
    this.authStore,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isAvailable = post.status == PostStatus.available;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Photo carousel or banner
              SizedBox(
                height: 190,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: post.photoPaths.isNotEmpty
                      ? PageView.builder(
                          itemCount: post.photoPaths.length,
                          itemBuilder: (_, idx) => Image.file(
                            File(post.photoPaths[idx]),
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _BannerFallback(post),
                          ),
                        )
                      : _BannerFallback(post),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      post.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: post.status.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      post.status.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: post.status.color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _MetaPill(icon: post.category.icon, text: post.category.label),
                  _MetaPill(
                    icon: Icons.inventory_2_outlined,
                    text: post.quantity,
                  ),
                  _MetaPill(
                    icon: Icons.verified_outlined,
                    text: post.condition.label,
                  ),
                  _MetaPill(
                    icon: Icons.calendar_today_outlined,
                    text: Formatters.date(post.createdAt),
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
                post.description.isNotEmpty
                    ? post.description
                    : 'No description provided.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.4,
                    ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.location_on_outlined, color: cs.primary, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${post.location}${post.pickupAvailable ? ' • Pickup available' : ''}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Donor Details Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Donor Details',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      post.donorName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    if (donor != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Tier: ${donor!.tier.label}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (donor!.email.isNotEmpty)
                        Text(
                          'Email: ${donor!.email}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      if (donor!.phone.isNotEmpty)
                        Text(
                          'Phone: ${donor!.phone}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      const SizedBox(height: 8),
                      if (donor!.phone.isNotEmpty || donor!.email.isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () async {
                            final info = [
                              donor!.name,
                              if (donor!.phone.isNotEmpty) donor!.phone,
                              if (donor!.email.isNotEmpty) donor!.email,
                            ].join(' • ');
                            await Clipboard.setData(ClipboardData(text: info));
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Donor contact copied to clipboard.'),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.copy_rounded, size: 16),
                          label: const Text('Copy Donor Contact'),
                        ),
                    ] else
                      Text(
                        'Verified Donara community contributor',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final receiver =
                            authStore?.currentUser?.fullName ?? 'Receiver';
                        final thread = await store.openOrCreateThread(
                          relatedId: post.id,
                          title: post.title,
                          contextLabel: 'Posted Item',
                          donorName: post.donorName,
                          receiverName: receiver,
                          category: post.category,
                        );
                        if (context.mounted) {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => ChatRoomScreen(
                                threadId: thread.id,
                                store: store,
                                authStore: authStore,
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.chat_bubble_outline_rounded),
                      label: const Text('Message Donor'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        final next = isAvailable
                            ? PostStatus.claimed
                            : PostStatus.available;
                        await store.updateDonationPostStatus(post.id, next);
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isAvailable
                                    ? 'Donation marked as claimed!'
                                    : 'Donation is available again.',
                              ),
                            ),
                          );
                        }
                      },
                      icon: Icon(
                        isAvailable
                            ? Icons.check_circle_outline_rounded
                            : Icons.replay_rounded,
                      ),
                      label: Text(
                        isAvailable ? 'Claim' : 'Available',
                      ),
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
