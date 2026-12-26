import 'package:material_ui/material_ui.dart';

enum PaymentMethod {
  upi('UPI', Icons.qr_code_rounded),
  bankTransfer('Bank Transfer', Icons.account_balance_rounded),
  card('Card', Icons.credit_card_rounded),
  cash('Cash', Icons.payments_rounded),
  cheque('Cheque', Icons.receipt_long_rounded);

  const PaymentMethod(this.label, this.icon);
  final String label;
  final IconData icon;

  static PaymentMethod fromName(String? value) {
    return PaymentMethod.values.firstWhere(
      (m) => m.name == value,
      orElse: () => PaymentMethod.upi,
    );
  }
}

enum DonationStatus {
  completed('Completed', Color(0xFF15803D)),
  pending('Pending', Color(0xFFD97706)),
  refunded('Refunded', Color(0xFFDC2626));

  const DonationStatus(this.label, this.color);
  final String label;
  final Color color;

  static DonationStatus fromName(String? value) {
    return DonationStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => DonationStatus.completed,
    );
  }
}

class Donation {
  final String id;
  final String receiptNumber;
  final String donorId;
  final String campaignId;
  final double amount;
  final DateTime date;
  final PaymentMethod paymentMethod;
  final DonationStatus status;
  final bool isRecurring;
  final String notes;

  const Donation({
    required this.id,
    required this.receiptNumber,
    required this.donorId,
    required this.campaignId,
    required this.amount,
    required this.date,
    required this.paymentMethod,
    this.status = DonationStatus.completed,
    this.isRecurring = false,
    this.notes = '',
  });

  Donation copyWith({
    String? id,
    String? receiptNumber,
    String? donorId,
    String? campaignId,
    double? amount,
    DateTime? date,
    PaymentMethod? paymentMethod,
    DonationStatus? status,
    bool? isRecurring,
    String? notes,
  }) {
    return Donation(
      id: id ?? this.id,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      donorId: donorId ?? this.donorId,
      campaignId: campaignId ?? this.campaignId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      isRecurring: isRecurring ?? this.isRecurring,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'receiptNumber': receiptNumber,
        'donorId': donorId,
        'campaignId': campaignId,
        'amount': amount,
        'date': date.toIso8601String(),
        'paymentMethod': paymentMethod.name,
        'status': status.name,
        'isRecurring': isRecurring,
        'notes': notes,
      };

  factory Donation.fromJson(Map<String, dynamic> json) => Donation(
        id: json['id'] as String,
        receiptNumber: json['receiptNumber'] as String,
        donorId: json['donorId'] as String,
        campaignId: json['campaignId'] as String,
        amount: (json['amount'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String),
        paymentMethod: PaymentMethod.fromName(json['paymentMethod'] as String?),
        status: DonationStatus.fromName(json['status'] as String?),
        isRecurring: (json['isRecurring'] as bool?) ?? false,
        notes: (json['notes'] as String?) ?? '',
      );
}
