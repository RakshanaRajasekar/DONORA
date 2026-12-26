import 'package:material_ui/material_ui.dart';

import '../state/donara_store.dart';
import '../utils/formatters.dart';
import '../widgets/donation_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/receipt_sheet.dart';
import 'add_donation_sheet.dart';
import 'chat_room_screen.dart';
import 'donors_screen.dart';

class DonorDetailScreen extends StatelessWidget {
  final String donorId;
  final DonaraStore store;

  const DonorDetailScreen({
    super.key,
    required this.donorId,
    required this.store,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final donor = store.donorById(donorId);
        if (donor == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Donor')),
            body: const Center(child: Text('Donor not found.')),
          );
        }

        final cs = Theme.of(context).colorScheme;
        final total = store.totalDonatedByDonor(donor.id);
        final history = store.donationsByDonor(donor.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(donor.name),
            actions: [
              IconButton(
                tooltip: 'Message Donor',
                onPressed: () async {
                  final thread = await store.openOrCreateThread(
                    relatedId: donor.id,
                    title: 'Chat with ${donor.name}',
                    contextLabel: 'Direct',
                    donorName: donor.name,
                    receiverName: 'Community Member',
                  );
                  if (context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ChatRoomScreen(
                          threadId: thread.id,
                          store: store,
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.chat_bubble_outline_rounded),
              ),
              IconButton(
                tooltip: 'Edit',
                onPressed: () =>
                    showDonorFormSheet(context, store: store, existing: donor),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete',
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete donor?'),
                      content: Text(
                        'Remove ${donor.name} from the donor directory?',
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
                    await store.deleteDonor(donor.id);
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
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: cs.primaryContainer,
                        child: Text(
                          donor.initials,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: cs.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        donor.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Chip(label: Text(donor.tier.label)),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest
                              .withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                Text(
                                  'Lifetime Giving',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(color: cs.onSurfaceVariant),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  store.formatAmount(total),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: cs.primary,
                                      ),
                                ),
                              ],
                            ),
                            Container(
                              width: 1,
                              height: 30,
                              color: cs.outlineVariant,
                            ),
                            Column(
                              children: [
                                Text(
                                  'Donations',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(color: cs.onSurfaceVariant),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${history.length}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 24),
                      if (donor.email.isNotEmpty)
                        _InfoLine(icon: Icons.email_outlined, text: donor.email),
                      if (donor.phone.isNotEmpty)
                        _InfoLine(icon: Icons.phone_outlined, text: donor.phone),
                      if (donor.address.isNotEmpty)
                        _InfoLine(
                          icon: Icons.location_on_outlined,
                          text: donor.address,
                        ),
                      _InfoLine(
                        icon: Icons.event_outlined,
                        text: 'Joined ${Formatters.date(donor.joinedAt)}',
                      ),
                      if (donor.notes.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            donor.notes,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                      fontStyle: FontStyle.italic,
                                    ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Contribution History',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              if (history.isEmpty)
                EmptyState(
                  icon: Icons.history_rounded,
                  title: 'No contributions yet',
                  subtitle: 'Record a gift from ${donor.name}.',
                  actionLabel: 'Record Gift',
                  onAction: () => showAddDonationSheet(
                    context,
                    store: store,
                    presetDonorId: donor.id,
                  ),
                )
              else
                ...history.map(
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
              presetDonorId: donor.id,
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Record Gift'),
          ),
        );
      },
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 17, color: cs.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
