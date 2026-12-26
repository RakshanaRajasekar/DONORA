import 'campaign.dart';

class ChatMessage {
  final String id;
  final String senderName;
  final String senderRole; // 'Donor' or 'Receiver'
  final String text;
  final DateTime sentAt;

  const ChatMessage({
    required this.id,
    required this.senderName,
    required this.senderRole,
    required this.text,
    required this.sentAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderName': senderName,
        'senderRole': senderRole,
        'text': text,
        'sentAt': sentAt.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        senderName: (json['senderName'] as String?) ?? 'Member',
        senderRole: (json['senderRole'] as String?) ?? 'Donor',
        text: (json['text'] as String?) ?? '',
        sentAt: DateTime.parse(json['sentAt'] as String),
      );
}

class ChatThread {
  final String id;
  final String relatedId;
  final String title;
  final String contextLabel; // e.g. 'Donation Request', 'Posted Item', 'Direct'
  final String donorName;
  final String receiverName;
  final CampaignCategory category;
  final List<ChatMessage> messages;
  final DateTime updatedAt;
  final int unreadCount;

  const ChatThread({
    required this.id,
    required this.relatedId,
    required this.title,
    required this.contextLabel,
    required this.donorName,
    required this.receiverName,
    this.category = CampaignCategory.others,
    this.messages = const [],
    required this.updatedAt,
    this.unreadCount = 0,
  });

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  ChatThread copyWith({
    String? id,
    String? relatedId,
    String? title,
    String? contextLabel,
    String? donorName,
    String? receiverName,
    CampaignCategory? category,
    List<ChatMessage>? messages,
    DateTime? updatedAt,
    int? unreadCount,
  }) {
    return ChatThread(
      id: id ?? this.id,
      relatedId: relatedId ?? this.relatedId,
      title: title ?? this.title,
      contextLabel: contextLabel ?? this.contextLabel,
      donorName: donorName ?? this.donorName,
      receiverName: receiverName ?? this.receiverName,
      category: category ?? this.category,
      messages: messages ?? this.messages,
      updatedAt: updatedAt ?? this.updatedAt,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'relatedId': relatedId,
        'title': title,
        'contextLabel': contextLabel,
        'donorName': donorName,
        'receiverName': receiverName,
        'category': category.name,
        'messages': messages.map((m) => m.toJson()).toList(),
        'updatedAt': updatedAt.toIso8601String(),
        'unreadCount': unreadCount,
      };

  factory ChatThread.fromJson(Map<String, dynamic> json) => ChatThread(
        id: json['id'] as String,
        relatedId: (json['relatedId'] as String?) ?? '',
        title: (json['title'] as String?) ?? 'Conversation',
        contextLabel: (json['contextLabel'] as String?) ?? 'Direct',
        donorName: (json['donorName'] as String?) ?? 'Donor',
        receiverName: (json['receiverName'] as String?) ?? 'Receiver',
        category: CampaignCategory.fromName(json['category'] as String?),
        messages: (json['messages'] as List<dynamic>?)
                ?.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        updatedAt: DateTime.parse(json['updatedAt'] as String),
        unreadCount: (json['unreadCount'] as int?) ?? 0,
      );
}
