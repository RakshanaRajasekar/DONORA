import 'package:material_ui/material_ui.dart';

import '../models/campaign.dart';
import '../models/chat_thread.dart';
import '../state/auth_store.dart';
import '../state/donara_store.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import 'chat_room_screen.dart';

class ChatInboxScreen extends StatefulWidget {
  final DonaraStore store;
  final AuthStore? authStore;

  const ChatInboxScreen({
    super.key,
    required this.store,
    this.authStore,
  });

  @override
  State<ChatInboxScreen> createState() => _ChatInboxScreenState();
}

class _ChatInboxScreenState extends State<ChatInboxScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _startNewChat() async {
    final user = widget.authStore?.currentUser?.fullName ?? 'Donor';
    final donorCtrl = TextEditingController(text: user);
    final receiverCtrl = TextEditingController();
    final subjectCtrl = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Conversation'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: subjectCtrl,
                decoration: const InputDecoration(
                  labelText: 'Topic / Item',
                  hintText: 'e.g. School Books Pickup',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: donorCtrl,
                decoration: const InputDecoration(labelText: 'Donor Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: receiverCtrl,
                decoration: const InputDecoration(
                  labelText: 'Receiver / Organization',
                  hintText: 'e.g. Sunrise Relief Shelter',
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
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Start Chat'),
          ),
        ],
      ),
    );

    if (created == true && mounted) {
      final thread = await widget.store.openOrCreateThread(
        relatedId: Formatters.generateId('direct'),
        title: subjectCtrl.text.trim().isEmpty
            ? 'Direct Conversation'
            : subjectCtrl.text.trim(),
        contextLabel: 'Direct',
        donorName: donorCtrl.text.trim().isEmpty ? 'Donor' : donorCtrl.text.trim(),
        receiverName: receiverCtrl.text.trim().isEmpty
            ? 'Community Member'
            : receiverCtrl.text.trim(),
        category: CampaignCategory.others,
      );
      if (mounted) {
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
    }

    donorCtrl.dispose();
    receiverCtrl.dispose();
    subjectCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final threads = widget.store.chatThreads.where((t) {
          if (_query.isEmpty) return true;
          final last = t.lastMessage?.text ?? '';
          final hay =
              '${t.title} ${t.donorName} ${t.receiverName} ${t.contextLabel} $last'
                  .toLowerCase();
          return hay.contains(_query);
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Messages'),
            actions: [
              IconButton(
                tooltip: 'New Chat',
                onPressed: _startNewChat,
                icon: const Icon(Icons.edit_square),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search donor & receiver chats...',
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
              Expanded(
                child: threads.isEmpty
                    ? EmptyState(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'No conversations yet',
                        subtitle:
                            'Message a donor or receiver from any donation post or request.',
                        actionLabel: 'New Chat',
                        onAction: _startNewChat,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                        itemCount: threads.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (ctx, i) {
                          final thread = threads[i];
                          return _ChatThreadCard(
                            thread: thread,
                            onTap: () {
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
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _startNewChat,
            icon: const Icon(Icons.chat_rounded),
            label: const Text('New Chat'),
          ),
        );
      },
    );
  }
}

class _ChatThreadCard extends StatelessWidget {
  final ChatThread thread;
  final VoidCallback onTap;

  const _ChatThreadCard({
    required this.thread,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final last = thread.lastMessage;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor:
                    thread.category.color.withValues(alpha: 0.14),
                child: Icon(
                  thread.category.icon,
                  color: thread.category.color,
                  size: 22,
                ),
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
                            thread.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Text(
                          Formatters.shortDate(thread.updatedAt),
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${thread.donorName} ↔ ${thread.receiverName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            last != null
                                ? '${last.senderName}: ${last.text}'
                                : 'No messages yet — tap to start chatting',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                          ),
                        ),
                        if (thread.unreadCount > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: cs.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${thread.unreadCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
