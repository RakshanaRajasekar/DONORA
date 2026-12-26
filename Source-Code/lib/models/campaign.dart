import 'package:material_ui/material_ui.dart';

enum CampaignCategory {
  education('Education', Icons.school_rounded, Color(0xFF2563EB)),
  healthcare('Healthcare', Icons.medical_services_rounded, Color(0xFFDC2626)),
  foodRelief('Food Relief', Icons.volunteer_activism_rounded, Color(0xFFD97706)),
  environment('Environment', Icons.eco_rounded, Color(0xFF15803D)),
  disaster('Disaster Relief', Icons.emergency_rounded, Color(0xFF9333EA)),
  community('Community', Icons.groups_rounded, Color(0xFF0F766E));

  const CampaignCategory(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  static CampaignCategory fromName(String? value) {
    return CampaignCategory.values.firstWhere(
      (c) => c.name == value,
      orElse: () => CampaignCategory.community,
    );
  }
}

enum CampaignStatus {
  active('Active'),
  completed('Completed'),
  paused('Paused');

  const CampaignStatus(this.label);
  final String label;

  static CampaignStatus fromName(String? value) {
    return CampaignStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => CampaignStatus.active,
    );
  }
}

class Campaign {
  final String id;
  final String title;
  final String description;
  final CampaignCategory category;
  final double goalAmount;
  final DateTime startDate;
  final DateTime endDate;
  final CampaignStatus status;

  const Campaign({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.goalAmount,
    required this.startDate,
    required this.endDate,
    this.status = CampaignStatus.active,
  });

  int get daysRemaining {
    final now = DateTime.now();
    final diff = endDate.difference(DateTime(now.year, now.month, now.day)).inDays;
    return diff < 0 ? 0 : diff;
  }

  bool get isEnded => endDate.isBefore(DateTime.now());

  Campaign copyWith({
    String? id,
    String? title,
    String? description,
    CampaignCategory? category,
    double? goalAmount,
    DateTime? startDate,
    DateTime? endDate,
    CampaignStatus? status,
  }) {
    return Campaign(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      goalAmount: goalAmount ?? this.goalAmount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category.name,
        'goalAmount': goalAmount,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'status': status.name,
      };

  factory Campaign.fromJson(Map<String, dynamic> json) => Campaign(
        id: json['id'] as String,
        title: json['title'] as String,
        description: (json['description'] as String?) ?? '',
        category: CampaignCategory.fromName(json['category'] as String?),
        goalAmount: (json['goalAmount'] as num).toDouble(),
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        status: CampaignStatus.fromName(json['status'] as String?),
      );
}
