import 'package:material_ui/material_ui.dart';

class AppSettings {
  final String organizationName;
  final String organizationEmail;
  final String organizationPhone;
  final String taxId;
  final String currencyCode;
  final String currencySymbol;
  final ThemeMode themeMode;

  const AppSettings({
    this.organizationName = 'Donara Foundation',
    this.organizationEmail = 'care@donara.org',
    this.organizationPhone = '+91 98400 12345',
    this.taxId = '80G-DNR-2026-0491',
    this.currencyCode = 'INR',
    this.currencySymbol = '₹',
    this.themeMode = ThemeMode.system,
  });

  static const List<Map<String, String>> supportedCurrencies = [
    {'code': 'INR', 'symbol': '₹', 'name': 'Indian Rupee'},
    {'code': 'USD', 'symbol': r'$', 'name': 'US Dollar'},
    {'code': 'EUR', 'symbol': '€', 'name': 'Euro'},
    {'code': 'GBP', 'symbol': '£', 'name': 'British Pound'},
  ];

  AppSettings copyWith({
    String? organizationName,
    String? organizationEmail,
    String? organizationPhone,
    String? taxId,
    String? currencyCode,
    String? currencySymbol,
    ThemeMode? themeMode,
  }) {
    return AppSettings(
      organizationName: organizationName ?? this.organizationName,
      organizationEmail: organizationEmail ?? this.organizationEmail,
      organizationPhone: organizationPhone ?? this.organizationPhone,
      taxId: taxId ?? this.taxId,
      currencyCode: currencyCode ?? this.currencyCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'organizationName': organizationName,
        'organizationEmail': organizationEmail,
        'organizationPhone': organizationPhone,
        'taxId': taxId,
        'currencyCode': currencyCode,
        'currencySymbol': currencySymbol,
        'themeMode': themeMode.name,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final modeStr = json['themeMode'] as String?;
    final mode = ThemeMode.values.firstWhere(
      (m) => m.name == modeStr,
      orElse: () => ThemeMode.system,
    );
    return AppSettings(
      organizationName: (json['organizationName'] as String?) ?? 'Donara Foundation',
      organizationEmail: (json['organizationEmail'] as String?) ?? 'care@donara.org',
      organizationPhone: (json['organizationPhone'] as String?) ?? '+91 98400 12345',
      taxId: (json['taxId'] as String?) ?? '80G-DNR-2026-0491',
      currencyCode: (json['currencyCode'] as String?) ?? 'INR',
      currencySymbol: (json['currencySymbol'] as String?) ?? '₹',
      themeMode: mode,
    );
  }
}
