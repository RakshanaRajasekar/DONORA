enum DonorTier {
  supporter('Supporter'),
  recurring('Recurring'),
  major('Major Donor'),
  corporate('Corporate');

  const DonorTier(this.label);
  final String label;

  static DonorTier fromName(String? value) {
    return DonorTier.values.firstWhere(
      (t) => t.name == value,
      orElse: () => DonorTier.supporter,
    );
  }
}

class Donor {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final DonorTier tier;
  final String notes;
  final DateTime joinedAt;

  const Donor({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.address = '',
    this.tier = DonorTier.supporter,
    this.notes = '',
    required this.joinedAt,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Donor copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? address,
    DonorTier? tier,
    String? notes,
    DateTime? joinedAt,
  }) {
    return Donor(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      tier: tier ?? this.tier,
      notes: notes ?? this.notes,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'tier': tier.name,
        'notes': notes,
        'joinedAt': joinedAt.toIso8601String(),
      };

  factory Donor.fromJson(Map<String, dynamic> json) => Donor(
        id: json['id'] as String,
        name: json['name'] as String,
        email: (json['email'] as String?) ?? '',
        phone: (json['phone'] as String?) ?? '',
        address: (json['address'] as String?) ?? '',
        tier: DonorTier.fromName(json['tier'] as String?),
        notes: (json['notes'] as String?) ?? '',
        joinedAt: DateTime.parse(json['joinedAt'] as String),
      );
}
