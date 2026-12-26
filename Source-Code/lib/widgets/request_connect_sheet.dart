import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/donation_request.dart';
import '../screens/chat_room_screen.dart';
import '../state/auth_store.dart';
import '../state/donara_store.dart';
import '../utils/formatters.dart';

Future<void> showRequestConnectSheet(
  BuildContext context, {
  required String requestId,
  required DonaraStore store,
  AuthStore? authStore,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _RequestConnectSheet(
      requestId: requestId,
      store: store,
      authStore: authStore,
    ),
  );
}

Future<bool> showAcceptRequestDialog(
  BuildContext context, {
  required DonationRequest request,
  required DonaraStore store,
  AuthStore? authStore,
}) async {
  final user = authStore?.currentUser;
  final nameCtrl = TextEditingController(text: user?.fullName ?? '');
  final contactCtrl = TextEditingController(
    text: user != null && user.phone.isNotEmpty
        ? user.phone
        : (user?.email ?? ''),
  );
  final noteCtrl = TextEditingController();

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Accept & Connect'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Connect with ${request.requesterName} for "${request.title}".',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Your Name (Donor)',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: contactCtrl,
              decoration: const InputDecoration(
                labelText: 'Phone or Email',
                hintText: 'Shared with receiver for pickup',
                prefixIcon: Icon(Icons.call_outlined),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Message (optional)',
                hintText: 'e.g. I can drop off tomorrow at 5 PM',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(ctx, true),
          icon: const Icon(Icons.check_rounded, size: 18),
          label: const Text('Accept Request'),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    await store.acceptRequest(
      request.id,
      donorName: nameCtrl.text,
      contact: contactCtrl.text,
      note: noteCtrl.text,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connected with ${request.requesterName}!'),
        ),
      );
    }
  }

  nameCtrl.dispose();
  contactCtrl.dispose();
  noteCtrl.dispose();
  return confirmed == true;
}

Future<bool> showRejectRequestDialog(
  BuildContext context, {
  required DonationRequest request,
  required DonaraStore store,
  AuthStore? authStore,
}) async {
  final reasonCtrl = TextEditingController();
  final byName = authStore?.currentUser?.fullName ?? 'Coordinator';

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Reject Request?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Decline "${request.title}" from ${request.requesterName}?',
            style: Theme.of(ctx).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: reasonCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Reason (optional)',
              hintText: 'e.g. Item unavailable or out of area',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(ctx).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Reject'),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    await store.rejectRequest(
      request.id,
      byName: byName,
      reason: reasonCtrl.text,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request marked as rejected.')),
      );
    }
  }

  reasonCtrl.dispose();
  return confirmed == true;
}

class _RequestConnectSheet extends StatefulWidget {
  final String requestId;
  final DonaraStore store;
  final AuthStore? authStore;

  const _RequestConnectSheet({
    required this.requestId,
    required this.store,
    this.authStore,
  });

  @override
  State<_RequestConnectSheet> createState() => _RequestConnectSheetState();
}

class _RequestConnectSheetState extends State<_RequestConnectSheet> {
  final _msgCtrl = TextEditingController();
  String _senderRole = 'Donor';

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(DonationRequest request) async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    final currentName = widget.authStore?.currentUser?.fullName;
    final senderName = _senderRole == 'Receiver'
        ? request.requesterName
        : (request.acceptedByDonor ?? currentName ?? 'Donor');

    _msgCtrl.clear();
    await widget.store.addRequestMessage(
      request.id,
      senderName: senderName,
      senderRole: _senderRole,
      message: text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final request = widget.store.requestById(widget.requestId);
        if (request == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Request not found.'),
          );
        }

        final cs = Theme.of(context).colorScheme;
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: request.category.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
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
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Receiver: ${request.requesterName}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: request.status.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          request.status.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: request.status.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (request.description.isNotEmpty)
                    Text(
                      request.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      if (request.quantityNeeded.isNotEmpty)
                        Text(
                          'Qty: ${request.quantityNeeded}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      if (request.location.isNotEmpty)
                        Text(
                          'Location: ${request.location}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),

                  // Connection banner if accepted or rejected
                  if (request.acceptedByDonor != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                              const Color(0xFF2563EB).withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.handshake_rounded,
                            color: Color(0xFF2563EB),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Connected Donor: ${request.acceptedByDonor}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                  ),
                                ),
                                if (request.donorContact != null)
                                  Text(
                                    request.donorContact!,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                          if (request.donorContact != null)
                            IconButton(
                              tooltip: 'Copy contact',
                              icon: const Icon(Icons.copy_rounded, size: 18),
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: request.donorContact!),
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Contact copied.'),
                                    ),
                                  );
                                }
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                  if (request.status == RequestStatus.rejected &&
                      request.rejectionReason != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cs.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Declined reason: ${request.rejectionReason}',
                        style: TextStyle(
                          color: cs.error,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 12),

                  // Accept / Reject / Fulfill / Reopen action row
                  Row(
                    children: [
                      if (request.status == RequestStatus.open ||
                          request.status == RequestStatus.inReview) ...[
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => showAcceptRequestDialog(
                              context,
                              request: request,
                              store: widget.store,
                              authStore: widget.authStore,
                            ),
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text('Accept'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: cs.error,
                            ),
                            onPressed: () => showRejectRequestDialog(
                              context,
                              request: request,
                              store: widget.store,
                              authStore: widget.authStore,
                            ),
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: const Text('Reject'),
                          ),
                        ),
                      ] else if (request.status == RequestStatus.accepted) ...[
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => widget.store.updateRequestStatus(
                              request.id,
                              RequestStatus.fulfilled,
                            ),
                            icon: const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 18,
                            ),
                            label: const Text('Mark Fulfilled'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => widget.store.updateRequestStatus(
                              request.id,
                              RequestStatus.open,
                            ),
                            child: const Text('Reopen'),
                          ),
                        ),
                      ] else ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => widget.store.updateRequestStatus(
                              request.id,
                              RequestStatus.open,
                            ),
                            icon: const Icon(Icons.replay_rounded, size: 18),
                            label: const Text('Reopen Request'),
                          ),
                        ),
                      ],
                    ],
                  ),

                  const Divider(height: 24),

                  // Donor <-> Receiver Connection Chat
                  Row(
                    children: [
                      Text(
                        'Donor & Receiver Chat',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () async {
                          final donor = request.acceptedByDonor ??
                              widget.authStore?.currentUser?.fullName ??
                              'Donor';
                          final thread = await widget.store.openOrCreateThread(
                            relatedId: request.id,
                            title: request.title,
                            contextLabel: 'Donation Request',
                            donorName: donor,
                            receiverName: request.requesterName,
                            category: request.category,
                          );
                          if (context.mounted) {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => ChatRoomScreen(
                                  threadId: thread.id,
                                  store: widget.store,
                                  authStore: widget.authStore,
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.open_in_new_rounded, size: 15),
                        label: const Text('Full Chat'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SegmentedButton<String>(
                      style: const ButtonStyle(
                        visualDensity: VisualDensity.compact,
                      ),
                      segments: const [
                        ButtonSegment(value: 'Donor', label: Text('Donor')),
                        ButtonSegment(
                          value: 'Receiver',
                          label: Text('Receiver'),
                        ),
                      ],
                      selected: {_senderRole},
                      onSelectionChanged: (s) =>
                          setState(() => _senderRole = s.first),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (request.messages.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(
                          alpha: 0.4,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'No messages yet. Send a message to coordinate pickup, quantity, or drop-off time.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                      ),
                    )
                  else
                    Container(
                      constraints: const BoxConstraints(maxHeight: 200),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(
                          alpha: 0.35,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: request.messages.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final m = request.messages[i];
                          final isDonor = m.senderRole == 'Donor';
                          return Align(
                            alignment: isDonor
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isDonor
                                    ? cs.primaryContainer
                                    : cs.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: cs.outlineVariant.withValues(
                                    alpha: 0.4,
                                  ),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${m.senderName} (${m.senderRole}) • ${Formatters.shortDate(m.sentAt)}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    m.message,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _msgCtrl,
                          decoration: InputDecoration(
                            hintText: 'Message as $_senderRole...',
                          ),
                          onSubmitted: (_) => _sendMessage(request),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: 'Send message',
                        onPressed: () => _sendMessage(request),
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
