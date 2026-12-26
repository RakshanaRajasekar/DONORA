import 'package:material_ui/material_ui.dart';

import 'campaign.dart';

enum ItemCondition {
  newItem('New'),
  gentlyUsed('Gently Used'),
  good('Good');

  const ItemCondition(this.label);
  final String label;

  static ItemCondition fromName(String? value) {
    return ItemCondition.values.firstWhere(
      (c) => c.name == value,
      orElse: () => ItemCondition.gentlyUsed,
    );
  }
}

enum PostStatus {
  available('Available', Color(0xFF0F766E)),
  claimed('Claimed', Color(0xFFD97706)),
  completed('Completed', Color(0xFF15803D));

  const PostStatus(this.label, this.color);
  final String label;
  final Color color;

  static PostStatus fromName(String? value) {
    return PostStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => PostStatus.available,
    );
  }
}

class DonationPost {
  final String id;
  final String title;
  final String donorName;
  final CampaignCategory category;
  final ItemCondition condition;
  final String description;
  final String quantity;
  final String location;
  final List<String> photoPaths;
  final bool pickupAvailable;
  final PostStatus status;
  final DateTime createdAt;

  const DonationPost({
    required this.id,
    required this.title,
    required this.donorName,
    required this.category,
    this.condition = ItemCondition.gentlyUsed,
    required this.description,
    required this.quantity,
    required this.location,
    this.photoPaths = const [],
    this.pickupAvailable = true,
    this.status = PostStatus.available,
    required this.createdAt,
  });

  DonationPost copyWith({
    String? id,
    String? title,
    String? donorName,
    CampaignCategory? category,
    ItemCondition? condition,
    String? description,
    String? quantity,
    String? location,
    List<String>? photoPaths,
    bool? pickupAvailable,
    PostStatus? status,
    DateTime? createdAt,
  }) {
    return DonationPost(
      id: id ?? this.id,
      title: title ?? this.title,
      donorName: donorName ?? this.donorName,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      location: location ?? this.location,
      photoPaths: photoPaths ?? this.photoPaths,
      pickupAvailable: pickupAvailable ?? this.pickupAvailable,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'donorName': donorName,
        'category': category.name,
        'condition': condition.name,
        'description': description,
        'quantity': quantity,
        'location': location,
        'photoPaths': photoPaths,
        'pickupAvailable': pickupAvailable,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };

  factory DonationPost.fromJson(Map<String, dynamic> json) => DonationPost(
        id: json['id'] as String,
        title: json['title'] as String,
        donorName: (json['donorName'] as String?) ?? 'Donara Member',
        category: CampaignCategory.fromName(json['category'] as String?),
        condition: ItemCondition.fromName(json['condition'] as String?),
        description: (json['description'] as String?) ?? '',
        quantity: (json['quantity'] as String?) ?? '',
        location: (json['location'] as String?) ?? '',
        photoPaths: (json['photoPaths'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        pickupAvailable: (json['pickupAvailable'] as bool?) ?? true,
        status: PostStatus.fromName(json['status'] as String?),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
