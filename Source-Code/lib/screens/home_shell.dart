import 'package:material_ui/material_ui.dart';

import '../state/auth_store.dart';
import '../state/donara_store.dart';
import 'add_donation_sheet.dart';
import 'campaigns_screen.dart';
import 'dashboard_screen.dart';
import 'donations_screen.dart';
import 'donors_screen.dart';
import 'reports_screen.dart';

class HomeShell extends StatefulWidget {
  final DonaraStore store;
  final AuthStore? authStore;

  const HomeShell({
    super.key,
    required this.store,
    this.authStore,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _goToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  Widget? _buildFab() {
    switch (_selectedIndex) {
      case 0:
      case 2:
        return FloatingActionButton.extended(
          onPressed: () => showAddDonationSheet(context, store: widget.store),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Donate'),
        );
      case 1:
        return FloatingActionButton.extended(
          onPressed: () => showCampaignFormSheet(context, store: widget.store),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Campaign'),
        );
      case 3:
        return FloatingActionButton.extended(
          onPressed: () => showDonorFormSheet(context, store: widget.store),
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text('Donor'),
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(
        store: widget.store,
        authStore: widget.authStore,
        onNavigateTab: _goToTab,
      ),
      CampaignsScreen(store: widget.store),
      DonationsScreen(store: widget.store),
      DonorsScreen(store: widget.store),
      ReportsScreen(store: widget.store),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      floatingActionButton: _buildFab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _goToTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign_rounded),
            label: 'Campaigns',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Donations',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded),
            label: 'Donors',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}
