import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/campaign.dart';
import '../models/chat_thread.dart';
import '../models/donation.dart';
import '../models/donation_post.dart';
import '../models/donation_request.dart';
import '../models/donor.dart';
import '../utils/formatters.dart';
import 'seed_data.dart';

class MonthlySummary {
  final DateTime month;
  final double total;
  final int count;

  const MonthlySummary({
    required this.month,
    required this.total,
    required this.count,
  });
}

class DonaraStore extends ChangeNotifier {
  static const _campaignsKey = 'donara_campaigns_v1';
  static const _donorsKey = 'donara_donors_v1';
  static const _donationsKey = 'donara_donations_v1';
  static const _requestsKey = 'donara_requests_v1';
  static const _postsKey = 'donara_posts_v1';
  static const _chatThreadsKey = 'donara_chat_threads_v1';
  static const _settingsKey = 'donara_settings_v1';
  static const _receiptSeqKey = 'donara_receipt_seq_v1';
  static const _seenWelcomeKey = 'donara_seen_welcome_v1';

  SharedPreferences? _prefs;
  bool _isLoaded = false;
  bool _hasSeenWelcome = false;

  List<Campaign> _campaigns = [];
  List<Donor> _donors = [];
  List<Donation> _donations = [];
  List<DonationRequest> _requests = [];
  List<DonationPost> _posts = [];
  List<ChatThread> _chatThreads = [];
  AppSettings _settings = const AppSettings();
  int _receiptSequence = 1012;

  bool get isLoaded => _isLoaded;
  bool get hasSeenWelcome => _hasSeenWelcome;
  List<Campaign> get campaigns => List.unmodifiable(_campaigns);
  List<Donor> get donors => List.unmodifiable(_donors);
  List<Donation> get donations {
    final sorted = [..._donations]..sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(sorted);
  }

  List<DonationRequest> get requests {
    final sorted = [..._requests]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  List<DonationPost> get donationPosts {
    final sorted = [..._posts]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  List<ChatThread> get chatThreads {
    final sorted = [..._chatThreads]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List.unmodifiable(sorted);
  }

  int get totalUnreadMessages =>
      _chatThreads.fold<int>(0, (sum, t) => sum + t.unreadCount);

  int get openRequestCount => _requests
      .where((r) =>
          r.status != RequestStatus.fulfilled &&
          r.status != RequestStatus.rejected)
      .length;

  AppSettings get settings => _settings;

  Future<void> init({SharedPreferences? prefs}) async {
    _prefs = prefs ?? await SharedPreferences.getInstance();
    final hasData = _prefs!.containsKey(_campaignsKey);

    if (hasData) {
      _campaigns = _decodeList(
        _prefs!.getString(_campaignsKey),
        Campaign.fromJson,
      );
      _donors = _decodeList(
        _prefs!.getString(_donorsKey),
        Donor.fromJson,
      );
      _donations = _decodeList(
        _prefs!.getString(_donationsKey),
        Donation.fromJson,
      );
      _requests = _prefs!.containsKey(_requestsKey)
          ? _decodeList(
              _prefs!.getString(_requestsKey),
              DonationRequest.fromJson,
            )
          : SeedData.requests();
      _posts = _prefs!.containsKey(_postsKey)
          ? _decodeList(
              _prefs!.getString(_postsKey),
              DonationPost.fromJson,
            )
          : SeedData.posts();
      _chatThreads = _prefs!.containsKey(_chatThreadsKey)
          ? _decodeList(
              _prefs!.getString(_chatThreadsKey),
              ChatThread.fromJson,
            )
          : SeedData.chatThreads();
      final settingsRaw = _prefs!.getString(_settingsKey);
      if (settingsRaw != null) {
        _settings = AppSettings.fromJson(
          jsonDecode(settingsRaw) as Map<String, dynamic>,
        );
      }
      _receiptSequence = _prefs!.getInt(_receiptSeqKey) ?? 1012;
    } else {
      _campaigns = SeedData.campaigns();
      _donors = SeedData.donors();
      _donations = SeedData.donations();
      _requests = SeedData.requests();
      _posts = SeedData.posts();
      _chatThreads = SeedData.chatThreads();
      _settings = const AppSettings();
      _receiptSequence = 1012;
      await _persistAll();
    }

    _hasSeenWelcome = _prefs!.getBool(_seenWelcomeKey) ?? false;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> markWelcomeSeen() async {
    _hasSeenWelcome = true;
    await _prefs?.setBool(_seenWelcomeKey, true);
    notifyListeners();
  }

  List<T> _decodeList<T>(
    String? raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _persistAll() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(
      _campaignsKey,
      jsonEncode(_campaigns.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _donorsKey,
      jsonEncode(_donors.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _donationsKey,
      jsonEncode(_donations.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _requestsKey,
      jsonEncode(_requests.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _postsKey,
      jsonEncode(_posts.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _chatThreadsKey,
      jsonEncode(_chatThreads.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(_settingsKey, jsonEncode(_settings.toJson()));
    await prefs.setInt(_receiptSeqKey, _receiptSequence);
  }

  // ---------- Lookups ----------
  Campaign? campaignById(String id) {
    for (final c in _campaigns) {
      if (c.id == id) return c;
    }
    return null;
  }

  Donor? donorById(String id) {
    for (final d in _donors) {
      if (d.id == id) return d;
    }
    return null;
  }

  // ---------- Computed Metrics ----------
  double get totalCollected => _donations
      .where((d) => d.status == DonationStatus.completed)
      .fold(0.0, (sum, d) => sum + d.amount);

  double get totalPending => _donations
      .where((d) => d.status == DonationStatus.pending)
      .fold(0.0, (sum, d) => sum + d.amount);

  int get completedDonationCount =>
      _donations.where((d) => d.status == DonationStatus.completed).length;

  int get activeCampaignCount =>
      _campaigns.where((c) => c.status == CampaignStatus.active).length;

  double get averageDonation {
    final completed =
        _donations.where((d) => d.status == DonationStatus.completed).toList();
    if (completed.isEmpty) return 0;
    return completed.fold(0.0, (s, d) => s + d.amount) / completed.length;
  }

  double get thisMonthTotal {
    final now = DateTime.now();
    return _donations
        .where((d) =>
            d.status == DonationStatus.completed &&
            d.date.year == now.year &&
            d.date.month == now.month)
        .fold(0.0, (sum, d) => sum + d.amount);
  }

  double raisedForCampaign(String campaignId) {
    return _donations
        .where((d) =>
            d.campaignId == campaignId && d.status == DonationStatus.completed)
        .fold(0.0, (sum, d) => sum + d.amount);
  }

  int donationCountForCampaign(String campaignId) =>
      _donations.where((d) => d.campaignId == campaignId).length;

  List<Donation> donationsForCampaign(String campaignId) =>
      donations.where((d) => d.campaignId == campaignId).toList();

  double totalDonatedByDonor(String donorId) {
    return _donations
        .where((d) => d.donorId == donorId && d.status == DonationStatus.completed)
        .fold(0.0, (sum, d) => sum + d.amount);
  }

  List<Donation> donationsByDonor(String donorId) =>
      donations.where((d) => d.donorId == donorId).toList();

  List<MonthlySummary> lastSixMonthsSummary() {
    final now = DateTime.now();
    final List<MonthlySummary> result = [];
    for (int i = 5; i >= 0; i--) {
      final monthDate = DateTime(now.year, now.month - i, 1);
      final matches = _donations.where((d) =>
          d.status == DonationStatus.completed &&
          d.date.year == monthDate.year &&
          d.date.month == monthDate.month);
      final total = matches.fold(0.0, (s, d) => s + d.amount);
      result.add(
        MonthlySummary(month: monthDate, total: total, count: matches.length),
      );
    }
    return result;
  }

  Map<PaymentMethod, double> totalsByPaymentMethod() {
    final map = <PaymentMethod, double>{};
    for (final method in PaymentMethod.values) {
      final sum = _donations
          .where((d) =>
              d.status == DonationStatus.completed && d.paymentMethod == method)
          .fold(0.0, (s, d) => s + d.amount);
      if (sum > 0) map[method] = sum;
    }
    return map;
  }

  Map<CampaignCategory, double> totalsByCategory() {
    final map = <CampaignCategory, double>{};
    for (final donation in _donations) {
      if (donation.status != DonationStatus.completed) continue;
      final campaign = campaignById(donation.campaignId);
      final category = campaign?.category ?? CampaignCategory.others;
      map[category] = (map[category] ?? 0) + donation.amount;
    }
    return map;
  }

  String nextReceiptNumber() {
    final year = DateTime.now().year;
    final num = _receiptSequence++;
    return 'DNR-$year-$num';
  }

  String formatAmount(double amount) =>
      Formatters.currency(amount, symbol: _settings.currencySymbol);

  String formatCompact(double amount) =>
      Formatters.compactCurrency(amount, symbol: _settings.currencySymbol);

  // ---------- Campaign CRUD ----------
  Future<void> addCampaign(Campaign campaign) async {
    _campaigns.insert(0, campaign);
    await _persistAll();
    notifyListeners();
  }

  Future<void> updateCampaign(Campaign campaign) async {
    final idx = _campaigns.indexWhere((c) => c.id == campaign.id);
    if (idx == -1) return;
    _campaigns[idx] = campaign;
    await _persistAll();
    notifyListeners();
  }

  Future<void> deleteCampaign(String id) async {
    _campaigns.removeWhere((c) => c.id == id);
    await _persistAll();
    notifyListeners();
  }

  // ---------- Donor CRUD ----------
  Future<void> addDonor(Donor donor) async {
    _donors.insert(0, donor);
    await _persistAll();
    notifyListeners();
  }

  Future<void> updateDonor(Donor donor) async {
    final idx = _donors.indexWhere((d) => d.id == donor.id);
    if (idx == -1) return;
    _donors[idx] = donor;
    await _persistAll();
    notifyListeners();
  }

  Future<void> deleteDonor(String id) async {
    _donors.removeWhere((d) => d.id == id);
    await _persistAll();
    notifyListeners();
  }

  // ---------- Donation CRUD ----------
  Future<void> addDonation(Donation donation) async {
    _donations.insert(0, donation);
    await _persistAll();
    notifyListeners();
  }

  Future<void> updateDonation(Donation donation) async {
    final idx = _donations.indexWhere((d) => d.id == donation.id);
    if (idx == -1) return;
    _donations[idx] = donation;
    await _persistAll();
    notifyListeners();
  }

  Future<void> deleteDonation(String id) async {
    _donations.removeWhere((d) => d.id == id);
    await _persistAll();
    notifyListeners();
  }

  Future<void> markDonationStatus(String id, DonationStatus status) async {
    final idx = _donations.indexWhere((d) => d.id == id);
    if (idx == -1) return;
    _donations[idx] = _donations[idx].copyWith(status: status);
    await _persistAll();
    notifyListeners();
  }

  // ---------- Donation Request CRUD ----------
  Future<void> addRequest(DonationRequest request) async {
    _requests.insert(0, request);
    await _persistAll();
    notifyListeners();
  }

  Future<void> updateRequestStatus(String id, RequestStatus status) async {
    final idx = _requests.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    _requests[idx] = _requests[idx].copyWith(
      status: status,
      clearConnection: status == RequestStatus.open,
    );
    await _persistAll();
    notifyListeners();
  }

  Future<void> acceptRequest(
    String id, {
    required String donorName,
    String contact = '',
    String note = '',
  }) async {
    final idx = _requests.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    final req = _requests[idx];
    final updatedMessages = [...req.messages];
    final text = note.trim().isNotEmpty
        ? note.trim()
        : 'Accepted this donation request and ready to coordinate.';
    updatedMessages.add(
      RequestMessage(
        id: Formatters.generateId('msg'),
        senderName: donorName.trim().isEmpty ? 'Donor' : donorName.trim(),
        senderRole: 'Donor',
        message: text,
        sentAt: DateTime.now(),
      ),
    );
    _requests[idx] = req.copyWith(
      status: RequestStatus.accepted,
      acceptedByDonor: donorName.trim().isEmpty ? 'Donor' : donorName.trim(),
      donorContact: contact.trim().isEmpty ? null : contact.trim(),
      messages: updatedMessages,
    );
    await _persistAll();
    notifyListeners();
  }

  Future<void> rejectRequest(
    String id, {
    required String byName,
    String reason = '',
  }) async {
    final idx = _requests.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    final req = _requests[idx];
    final updatedMessages = [...req.messages];
    final cleanReason = reason.trim();
    updatedMessages.add(
      RequestMessage(
        id: Formatters.generateId('msg'),
        senderName: byName.trim().isEmpty ? 'Coordinator' : byName.trim(),
        senderRole: 'Donor',
        message: cleanReason.isNotEmpty
            ? 'Request declined: $cleanReason'
            : 'Request declined.',
        sentAt: DateTime.now(),
      ),
    );
    _requests[idx] = req.copyWith(
      status: RequestStatus.rejected,
      rejectionReason: cleanReason.isEmpty ? null : cleanReason,
      messages: updatedMessages,
    );
    await _persistAll();
    notifyListeners();
  }

  Future<void> addRequestMessage(
    String requestId, {
    required String senderName,
    required String senderRole,
    required String message,
  }) async {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final clean = message.trim();
    if (clean.isEmpty) return;
    final req = _requests[idx];
    final updatedMessages = [
      ...req.messages,
      RequestMessage(
        id: Formatters.generateId('msg'),
        senderName: senderName.trim().isEmpty ? senderRole : senderName.trim(),
        senderRole: senderRole,
        message: clean,
        sentAt: DateTime.now(),
      ),
    ];
    _requests[idx] = req.copyWith(messages: updatedMessages);
    await _persistAll();
    notifyListeners();
  }

  DonationRequest? requestById(String id) {
    for (final r in _requests) {
      if (r.id == id) return r;
    }
    return null;
  }

  Future<void> deleteRequest(String id) async {
    _requests.removeWhere((r) => r.id == id);
    await _persistAll();
    notifyListeners();
  }

  // ---------- Donation Item Post CRUD ----------
  Future<void> addDonationPost(DonationPost post) async {
    _posts.insert(0, post);
    await _persistAll();
    notifyListeners();
  }

  Future<void> updateDonationPostStatus(String id, PostStatus status) async {
    final idx = _posts.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    _posts[idx] = _posts[idx].copyWith(status: status);
    await _persistAll();
    notifyListeners();
  }

  Future<void> deleteDonationPost(String id) async {
    _posts.removeWhere((p) => p.id == id);
    await _persistAll();
    notifyListeners();
  }

  // ---------- In-App Chat CRUD ----------
  ChatThread? chatThreadById(String id) {
    for (final t in _chatThreads) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<ChatThread> openOrCreateThread({
    required String relatedId,
    required String title,
    required String contextLabel,
    required String donorName,
    required String receiverName,
    CampaignCategory category = CampaignCategory.others,
  }) async {
    for (final existing in _chatThreads) {
      if (relatedId.isNotEmpty && existing.relatedId == relatedId) {
        return existing;
      }
    }
    final thread = ChatThread(
      id: Formatters.generateId('cht'),
      relatedId: relatedId,
      title: title,
      contextLabel: contextLabel,
      donorName: donorName,
      receiverName: receiverName,
      category: category,
      updatedAt: DateTime.now(),
    );
    _chatThreads.insert(0, thread);
    await _persistAll();
    notifyListeners();
    return thread;
  }

  Future<void> sendChatMessage(
    String threadId, {
    required String senderName,
    required String senderRole,
    required String text,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final idx = _chatThreads.indexWhere((t) => t.id == threadId);
    if (idx == -1) return;

    final thread = _chatThreads[idx];
    final updatedMessages = [
      ...thread.messages,
      ChatMessage(
        id: Formatters.generateId('cmsg'),
        senderName: senderName.trim().isEmpty ? senderRole : senderName.trim(),
        senderRole: senderRole,
        text: clean,
        sentAt: DateTime.now(),
      ),
    ];
    _chatThreads[idx] = thread.copyWith(
      messages: updatedMessages,
      updatedAt: DateTime.now(),
      unreadCount: 0,
    );
    await _persistAll();
    notifyListeners();
  }

  Future<void> markThreadRead(String threadId) async {
    final idx = _chatThreads.indexWhere((t) => t.id == threadId);
    if (idx == -1 || _chatThreads[idx].unreadCount == 0) return;
    _chatThreads[idx] = _chatThreads[idx].copyWith(unreadCount: 0);
    await _persistAll();
    notifyListeners();
  }

  // ---------- Settings ----------
  Future<void> updateSettings(AppSettings settings) async {
    _settings = settings;
    await _persistAll();
    notifyListeners();
  }

  Future<void> resetToSampleData() async {
    _campaigns = SeedData.campaigns();
    _donors = SeedData.donors();
    _donations = SeedData.donations();
    _requests = SeedData.requests();
    _posts = SeedData.posts();
    _chatThreads = SeedData.chatThreads();
    _receiptSequence = 1012;
    await _persistAll();
    notifyListeners();
  }

  Future<void> clearAllData() async {
    _campaigns = [];
    _donors = [];
    _donations = [];
    _requests = [];
    _posts = [];
    _chatThreads = [];
    await _persistAll();
    notifyListeners();
  }

  // ---------- Export ----------
  String exportDonationsCsv() {
    final buffer = StringBuffer();
    buffer.writeln(
      'Receipt,Date,Donor,Campaign,Amount,Currency,Method,Status,Recurring,Notes',
    );
    for (final d in donations) {
      final donorName = donorById(d.donorId)?.name ?? 'Unknown Donor';
      final campaignTitle =
          campaignById(d.campaignId)?.title ?? 'General Fund';
      buffer.writeln([
        Formatters.escapeCsv(d.receiptNumber),
        Formatters.date(d.date),
        Formatters.escapeCsv(donorName),
        Formatters.escapeCsv(campaignTitle),
        d.amount.toStringAsFixed(2),
        _settings.currencyCode,
        d.paymentMethod.label,
        d.status.label,
        d.isRecurring ? 'Yes' : 'No',
        Formatters.escapeCsv(d.notes),
      ].join(','));
    }
    return buffer.toString();
  }
}
