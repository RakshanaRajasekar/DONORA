import 'package:material_ui/material_ui.dart';

import '../state/auth_store.dart';
import '../state/donara_store.dart';
import '../utils/formatters.dart';

class ChatRoomScreen extends StatefulWidget {
  final String threadId;
  final DonaraStore store;
  final AuthStore? authStore;

  const ChatRoomScreen({
    super.key,
    required this.threadId,
    required this.store,
    this.authStore,
  });

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  String _senderRole = 'Donor';

  static const _quickReplies = [
    'When can I pick up?',
    'Items are packed & ready',
    'I am on my way',
    'Thank you so much!',
  ];

  @override
  void initState() {
    super.initState();
    widget.store.markThreadRead(widget.threadId);
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _msgCtrl.text).trim();
    if (text.isEmpty) return;
    final thread = widget.store.chatThreadById(widget.threadId);
    if (thread == null) return;

    final currentName = widget.authStore?.currentUser?.fullName;
    final senderName = _senderRole == 'Donor'
        ? (thread.donorName.isNotEmpty
            ? thread.donorName
            : (currentName ?? 'Donor'))
        : (thread.receiverName.isNotEmpty
            ? thread.receiverName
            : (currentName ?? 'Receiver'));

    if (preset == null) _msgCtrl.clear();

    await widget.store.sendChatMessage(
      widget.threadId,
      senderName: senderName,
      senderRole: _senderRole,
      text: text,
    );

    if (_scrollCtrl.hasClients) {
      await Future<void>.delayed(const Duration(milliseconds: 80));
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final thread = widget.store.chatThreadById(widget.threadId);
        if (thread == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Chat')),
            body: const Center(child: Text('Conversation not found.')),
          );
        }

        final cs = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor:
                      thread.category.color.withValues(alpha: 0.14),
                  child: Icon(
                    thread.category.icon,
                    size: 18,
                    color: thread.category.color,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        thread.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${thread.donorName} ↔ ${thread.receiverName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    thread.contextLabel,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              // Role bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
                  border: Border(
                    bottom: BorderSide(
                      color: cs.outlineVariant.withValues(alpha: 0.4),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      'Chatting as:',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.onSurfaceVariant,
                          ),
                    ),
                    const Spacer(),
                    SegmentedButton<String>(
                      style: const ButtonStyle(
                        visualDensity: VisualDensity.compact,
                      ),
                      segments: const [
                        ButtonSegment(
                          value: 'Donor',
                          label: Text('Donor'),
                          icon: Icon(Icons.volunteer_activism_outlined, size: 15),
                        ),
                        ButtonSegment(
                          value: 'Receiver',
                          label: Text('Receiver'),
                          icon: Icon(Icons.handshake_outlined, size: 15),
                        ),
                      ],
                      selected: {_senderRole},
                      onSelectionChanged: (s) =>
                          setState(() => _senderRole = s.first),
                    ),
                  ],
                ),
              ),

              // Message list
              Expanded(
                child: thread.messages.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 46,
                                color: cs.primary.withValues(alpha: 0.65),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Start the conversation',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Coordinate pickup, drop-off location, and item details directly with ${thread.receiverName}.',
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
                    : ListView.separated(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        itemCount: thread.messages.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final msg = thread.messages[index];
                          final isDonor = msg.senderRole == 'Donor';
                          return Align(
                            alignment: isDonor
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.78,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isDonor
                                      ? cs.primary
                                      : cs.surfaceContainerHighest
                                          .withValues(alpha: 0.7),
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(16),
                                    topRight: const Radius.circular(16),
                                    bottomLeft:
                                        Radius.circular(isDonor ? 16 : 4),
                                    bottomRight:
                                        Radius.circular(isDonor ? 4 : 16),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          msg.senderName,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: isDonor
                                                ? Colors.white70
                                                : cs.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '• ${msg.senderRole}',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w600,
                                            color: isDonor
                                                ? Colors.white60
                                                : cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      msg.text,
                                      style: TextStyle(
                                        fontSize: 14,
                                        height: 1.35,
                                        color: isDonor
                                            ? Colors.white
                                            : cs.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Align(
                                      alignment: Alignment.bottomRight,
                                      child: Text(
                                        Formatters.dateTime(msg.sentAt),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: isDonor
                                              ? Colors.white60
                                              : cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // Quick reply chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                child: Row(
                  children: _quickReplies
                      .map(
                        (reply) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            label: Text(
                              reply,
                              style: const TextStyle(fontSize: 12),
                            ),
                            onPressed: () => _send(reply),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),

              // Input bar
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _msgCtrl,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: 'Message as $_senderRole...',
                          ),
                          onSubmitted: (_) => _send(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: 'Send message',
                        onPressed: _send,
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
