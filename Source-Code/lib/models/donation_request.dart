import 'package:material_ui/material_ui.dart';

import 'campaign.dart';

enum RequestUrgency {
  low('Low', Color(0xFF0369A1)),
  medium('Medium', Color(0xFFD97706)),
  urgent('Urgent', Color(0xFFDC2626));

  const RequestUrgency(this.label, this.color);
  final String label;
  final Color color;

  static RequestUrgency fromName(String? value) {
    return RequestUrgency.values.firstWhere(
      (u) => u.name == value,
      orElse: () => RequestUrgency.medium,
    );
  }
}

enum RequestStatus {
  open('Open', Color(0xFF0F766E)),
  accepted('Accepted', Color(0xFF2563EB)),
  rejected('Rejected', Color(0xFFDC2626)),
  inReview('In Review', Color(0xFFD97706)),
  fulfilled('Fulfilled', Color(0xFF15803D));

  const RequestStatus(this.label, this.color);
  final String label;
  final Color color;

  static RequestStatus fromName(String? value) {
    return RequestStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => RequestStatus.open,
    );
  }
}

class RequestMessage {
  final String id;
  final String senderName;
  final String senderRole; // 'Donor' or 'Receiver'
  final String message;
  final DateTime sentAt;

  const RequestMessage({
    required this.id,
    required this.senderName,
    required this.senderRole,
    required this.message,
    required this.sentAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderName': senderName,
        'senderRole': senderRole,
        'message': message,
        'sentAt': sentAt.toIso8601String(),
      };

  factory RequestMessage.fromJson(Map<String, dynamic> json) => RequestMessage(
        id: json['id'] as String,
        senderName: (json['senderName'] as String?) ?? 'Member',
        senderRole: (json['senderRole'] as String?) ?? 'Donor',
        message: (json['message'] as String?) ?? '',
        sentAt: DateTime.parse(json['sentAt'] as String),
      );
}

class DonationRequest {
  final String id;
  final String title;
  final String requesterName;
  final CampaignCategory category;
  final String description;
  final String quantityNeeded;
  final String location;
  final RequestUrgency urgency;
  final RequestStatus status;
  final DateTime createdAt;
  final String? acceptedByDonor;
  final String? donorContact;
  final String? rejectionReason;
  final List<RequestMessage> messages;

  const DonationRequest({
    required this.id,
    required this.title,
    required this.requesterName,
    required this.category,
    required this.description,
    required this.quantityNeeded,
    required this.location,
    this.urgency = RequestUrgency.medium,
    this.status = RequestStatus.open,
    required this.createdAt,
    this.acceptedByDonor,
    this.donorContact,
    this.rejectionReason,
    this.messages = const [],
  });

  DonationRequest copyWith({
    String? id,
    String? title,
    String? requesterName,
    CampaignCategory? category,
    String? description,
    String? quantityNeeded,
    String? location,
    RequestUrgency? urgency,
    RequestStatus? status,
    DateTime? createdAt,
    String? acceptedByDonor,
    String? donorContact,
    String? rejectionReason,
    List<RequestMessage>? messages,
    bool clearConnection = false,
  }) {
    return DonationRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      requesterName: requesterName ?? this.requesterName,
      category: category ?? this.category,
      description: description ?? this.description,
      quantityNeeded: quantityNeeded ?? this.quantityNeeded,
      location: location ?? this.location,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      acceptedByDonor:
          clearConnection ? null : (acceptedByDonor ?? this.acceptedByDonor),
      donorContact:
          clearConnection ? null : (donorContact ?? this.donorContact),
      rejectionReason:
          clearConnection ? null : (rejectionReason ?? this.rejectionReason),
      messages: messages ?? this.messages,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'requesterName': requesterName,
        'category': category.name,
        'description': description,
        'quantityNeeded': quantityNeeded,
        'location': location,
        'urgency': urgency.name,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        if (acceptedByDonor != null) 'acceptedByDonor': acceptedByDonor,
        if (donorContact != null) 'donorContact': donorContact,
        if (rejectionReason != null) 'rejectionReason': rejectionReason,
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory DonationRequest.fromJson(Map<String, dynamic> json) =>
      DonationRequest(
        id: json['id'] as String,
        title: json['title'] as String,
        requesterName: (json['requesterName'] as String?) ?? 'Community Member',
        category: CampaignCategory.fromName(json['category'] as String?),
        description: (json['description'] as String?) ?? '',
        quantityNeeded: (json['quantityNeeded'] as String?) ?? '',
        location: (json['location'] as String?) ?? '',
        urgency: RequestUrgency.fromName(json['urgency'] as String?),
        status: RequestStatus.fromName(json['status'] as String?),
        createdAt: DateTime.parse(json['createdAt'] as String),
        acceptedByDonor: json['acceptedByDonor'] as String?,
        donorContact: json['donorContact'] as String?,
        rejectionReason: json['rejectionReason'] as String?,
        messages: (json['messages'] as List<dynamic>?)
                ?.map(
                  (e) => RequestMessage.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            const [],
      );
}
