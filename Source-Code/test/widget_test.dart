import 'package:donara/main.dart';
import 'package:donara/models/campaign.dart';
import 'package:donara/models/donation.dart';
import 'package:donara/models/donation_request.dart';
import 'package:donara/models/donor.dart';
import 'package:donara/state/auth_store.dart';
import 'package:donara/state/donara_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('DonaraStore seeds initial data and supports CRUD', () async {
    final store = DonaraStore();
    await store.init();

    expect(store.campaigns, isNotEmpty);
    expect(store.donors, isNotEmpty);
    expect(store.donations, isNotEmpty);
    expect(store.totalCollected, greaterThan(0));

    final initialCampaignCount = store.campaigns.length;
    final newCampaign = Campaign(
      id: 'cmp_test',
      title: 'Test Relief Fund',
      description: 'Testing campaign creation',
      category: CampaignCategory.medicalSupplies,
      goalAmount: 50000,
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 30)),
    );
    await store.addCampaign(newCampaign);
    expect(store.campaigns.length, initialCampaignCount + 1);

    final newDonor = Donor(
      id: 'dnr_test',
      name: 'Kavya Sharma',
      email: 'kavya@example.com',
      phone: '+91 90000 11111',
      joinedAt: DateTime.now(),
    );
    await store.addDonor(newDonor);
    expect(store.donorById('dnr_test')?.name, 'Kavya Sharma');

    final beforeRaised = store.raisedForCampaign('cmp_test');
    final newDonation = Donation(
      id: 'don_test',
      receiptNumber: store.nextReceiptNumber(),
      donorId: newDonor.id,
      campaignId: newCampaign.id,
      amount: 12500,
      date: DateTime.now(),
      paymentMethod: PaymentMethod.upi,
      status: DonationStatus.completed,
    );
    await store.addDonation(newDonation);
    expect(store.raisedForCampaign('cmp_test'), beforeRaised + 12500);

    final csv = store.exportDonationsCsv();
    expect(csv, contains('Kavya Sharma'));
    expect(csv, contains('Test Relief Fund'));
  });

  test('DonaraStore supports accepting, rejecting, and messaging on requests',
      () async {
    final store = DonaraStore();
    await store.init();

    expect(store.requests, isNotEmpty);
    final first = store.requests.first;

    // Accept & connect
    await store.acceptRequest(
      first.id,
      donorName: 'Aarav Mehta',
      contact: '+91 98201 44120',
      note: 'Dropping off kits at 5 PM',
    );
    var updated = store.requestById(first.id)!;
    expect(updated.status, RequestStatus.accepted);
    expect(updated.acceptedByDonor, 'Aarav Mehta');
    expect(updated.donorContact, '+91 98201 44120');
    expect(updated.messages.length, 1);

    // Receiver replies
    await store.addRequestMessage(
      first.id,
      senderName: updated.requesterName,
      senderRole: 'Receiver',
      message: 'Thank you, see you at the main gate!',
    );
    updated = store.requestById(first.id)!;
    expect(updated.messages.length, 2);
    expect(updated.messages.last.senderRole, 'Receiver');

    // Reject another request
    final second = store.requests[1];
    await store.rejectRequest(
      second.id,
      byName: 'Coordinator',
      reason: 'Out of service area',
    );
    final rejected = store.requestById(second.id)!;
    expect(rejected.status, RequestStatus.rejected);
    expect(rejected.rejectionReason, 'Out of service area');
  });

  test('DonaraStore manages in-app chat threads and messages', () async {
    final store = DonaraStore();
    await store.init();

    expect(store.chatThreads, isNotEmpty);
    expect(store.totalUnreadMessages, greaterThanOrEqualTo(1));

    final thread = await store.openOrCreateThread(
      relatedId: 'pst_chat_test',
      title: 'Winter Blankets',
      contextLabel: 'Posted Item',
      donorName: 'Priya Nair',
      receiverName: 'Hope Shelter',
      category: CampaignCategory.householdItems,
    );

    await store.sendChatMessage(
      thread.id,
      senderName: 'Priya Nair',
      senderRole: 'Donor',
      text: 'I can drop off 10 blankets at 4 PM.',
    );

    final updated = store.chatThreadById(thread.id)!;
    expect(updated.messages.length, 1);
    expect(updated.messages.first.text, contains('10 blankets'));
    expect(updated.unreadCount, 0);
  });

  test('AuthStore handles secure registration, hashing, OTP, and lockout',
      () async {
    final auth = AuthStore();
    await auth.init();

    // Weak password rejected
    final weak = await auth.register(
      fullName: 'Rakshana Devi',
      email: 'rakshana@example.com',
      phone: '+91 98400 12345',
      password: 'simplepassword',
      confirmPassword: 'simplepassword',
    );
    expect(weak.success, isFalse);

    // Valid registration
    final reg = await auth.register(
      fullName: 'Rakshana Devi',
      email: 'rakshana@example.com',
      phone: '+91 98400 12345',
      password: 'Strong@Password1',
      confirmPassword: 'Strong@Password1',
    );
    expect(reg.success, isTrue);
    expect(auth.isAuthenticated, isTrue);
    expect(auth.currentUser!.passwordHash, isNot('Strong@Password1'));
    expect(auth.currentUser!.passwordSalt, isNotEmpty);

    // Duplicate email rejected
    final dup = await auth.register(
      fullName: 'Duplicate User',
      email: 'RAKSHANA@example.com',
      phone: '+91 99999 88888',
      password: 'Strong@Password1',
      confirmPassword: 'Strong@Password1',
    );
    expect(dup.success, isFalse);

    // Sign out & login with email + password
    await auth.signOut();
    expect(auth.isAuthenticated, isFalse);

    final loginOk = await auth.loginWithPassword(
      identifier: 'rakshana@example.com',
      password: 'Strong@Password1',
    );
    expect(loginOk.success, isTrue);

    // OTP login flow
    await auth.signOut();
    final otpReq = await auth.requestOtp('+91 98400 12345');
    expect(otpReq.success, isTrue);
    expect(otpReq.debugOtp?.length, 6);

    final otpLogin = await auth.verifyOtpAndLogin(
      phone: '+91 98400 12345',
      otp: otpReq.debugOtp!,
    );
    expect(otpLogin.success, isTrue);

    // Lockout after 5 failed password attempts
    await auth.signOut();
    for (int i = 0; i < 5; i++) {
      final fail = await auth.loginWithPassword(
        identifier: 'rakshana@example.com',
        password: 'Wrong@Password1',
      );
      expect(fail.success, isFalse);
    }
    expect(auth.isLockedOut, isTrue);
  });

  testWidgets(
      'DonaraApp shows splash screen, welcome guide, then auth screen when signed out',
      (tester) async {
    final store = DonaraStore();
    final auth = AuthStore();
    await store.init();
    await auth.init();

    await tester.pumpWidget(DonaraApp(store: store, authStore: auth));
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Donara'), findsOneWidget);
    expect(find.text('Empowering Generosity'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pumpAndSettle();

    // Welcome page slide 1
    expect(find.text('Give, Request &\nLift Your Community'), findsOneWidget);

    // Advance to slide 2 (donate items)
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('How to Donate\nItems & Essentials'), findsOneWidget);

    // Advance to slide 3 (request a donation)
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('How to Request\na Donation'), findsOneWidget);

    // Advance to slide 4 (help your community)
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('How You Can Help\nYour Community'), findsOneWidget);

    // Skip to Auth screen
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Email / Password'), findsOneWidget);
    expect(find.text('Phone + OTP'), findsOneWidget);
  });

  testWidgets('DonaraApp renders dashboard and switches tabs when signed in',
      (tester) async {
    final store = DonaraStore();
    final auth = AuthStore();
    await store.init();
    await auth.init();
    await auth.register(
      fullName: 'Rakshana Devi',
      email: 'rakshana@example.com',
      phone: '+91 98400 12345',
      password: 'Strong@Password1',
      confirmPassword: 'Strong@Password1',
    );

    await tester.pumpWidget(
      DonaraApp(store: store, authStore: auth, enableSplashDelay: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('Donara'), findsOneWidget);
    expect(find.text('Total Raised'), findsOneWidget);
    expect(find.text('Donation Categories'), findsOneWidget);
    expect(find.byIcon(Icons.search_rounded), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Donation Requests'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Donation Requests'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Recent Donations'),
      350,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Recent Donations'), findsOneWidget);

    Finder navItem(String label) => find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        );

    await tester.tap(navItem('Campaigns'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.search_rounded), findsWidgets);

    await tester.tap(navItem('Donations'));
    await tester.pumpAndSettle();
    expect(find.text('Donations'), findsWidgets);

    await tester.tap(navItem('Donors'));
    await tester.pumpAndSettle();
    expect(find.text('Aarav Mehta'), findsWidgets);

    await tester.tap(navItem('Reports'));
    await tester.pumpAndSettle();
    expect(find.text('Reports & Analytics'), findsOneWidget);
    expect(find.text('Last 6 Months'), findsOneWidget);
  });
}
