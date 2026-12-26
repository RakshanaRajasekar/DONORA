import 'package:donara/main.dart';
import 'package:donara/models/campaign.dart';
import 'package:donara/models/donation.dart';
import 'package:donara/models/donor.dart';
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
      category: CampaignCategory.disaster,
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

  testWidgets('DonaraApp renders splash screen branding', (tester) async {
    final store = DonaraStore();
    await store.init();

    await tester.pumpWidget(DonaraApp(store: store));
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Donara'), findsOneWidget);
    expect(find.text('Empowering Generosity'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pumpAndSettle();
    expect(find.text('Total Raised'), findsOneWidget);
  });

  testWidgets('DonaraApp renders dashboard and switches tabs', (tester) async {
    final store = DonaraStore();
    await store.init();

    await tester.pumpWidget(
      DonaraApp(store: store, enableSplashDelay: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('Donara'), findsOneWidget);
    expect(find.text('Total Raised'), findsOneWidget);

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
