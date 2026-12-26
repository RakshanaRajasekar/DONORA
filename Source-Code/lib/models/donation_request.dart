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
      );
}
