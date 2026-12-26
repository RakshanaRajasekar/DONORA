import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../state/auth_store.dart';
import '../state/donara_store.dart';
import 'project_details_screen.dart';
import 'welcome_screen.dart';

class SettingsScreen extends StatefulWidget {
  final DonaraStore store;
  final AuthStore? authStore;

  const SettingsScreen({
    super.key,
    required this.store,
    this.authStore,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _orgCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _taxCtrl;
  late String _currencyCode;
  late String _currencySymbol;
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    final s = widget.store.settings;
    _orgCtrl = TextEditingController(text: s.organizationName);
    _emailCtrl = TextEditingController(text: s.organizationEmail);
    _phoneCtrl = TextEditingController(text: s.organizationPhone);
    _taxCtrl = TextEditingController(text: s.taxId);
    _currencyCode = s.currencyCode;
    _currencySymbol = s.currencySymbol;
    _themeMode = s.themeMode;
  }

  @override
  void dispose() {
    _orgCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _taxCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await widget.store.updateSettings(
      AppSettings(
        organizationName: _orgCtrl.text.trim().isEmpty
            ? 'Donara Foundation'
            : _orgCtrl.text.trim(),
        organizationEmail: _emailCtrl.text.trim(),
        organizationPhone: _phoneCtrl.text.trim(),
        taxId: _taxCtrl.text.trim(),
        currencyCode: _currencyCode,
        currencySymbol: _currencySymbol,
        themeMode: _themeMode,
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.authStore?.currentUser != null) ...[
            Text(
              'Account',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: cs.primaryContainer,
                  child: Text(
                    widget.authStore!.currentUser!.initials,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: cs.primary,
                    ),
                  ),
                ),
                title: Text(
                  widget.authStore!.currentUser!.fullName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${widget.authStore!.currentUser!.email}\n${widget.authStore!.currentUser!.phone}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  tooltip: 'Sign out',
                  icon: Icon(Icons.logout_rounded, color: cs.error),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Sign out?'),
                        content: const Text(
                          'You will need your email/phone and password or OTP to sign back in.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: cs.error,
                            ),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Sign Out'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) {
                      await widget.authStore!.signOut();
                      if (context.mounted) {
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst);
                      }
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          Text(
            'Organization Profile',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _orgCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Organization Name',
                      prefixIcon: Icon(Icons.apartment_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _emailCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _phoneCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Phone',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _taxCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Tax / Registration ID (for receipts)',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Preferences',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _currencyCode,
                    decoration: const InputDecoration(labelText: 'Currency'),
                    items: AppSettings.supportedCurrencies
                        .map(
                          (c) => DropdownMenuItem(
                            value: c['code'],
                            child: Text(
                              '${c['symbol']}  ${c['code']} — ${c['name']}',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (code) {
                      if (code == null) return;
                      final match = AppSettings.supportedCurrencies
                          .firstWhere((c) => c['code'] == code);
                      setState(() {
                        _currencyCode = match['code']!;
                        _currencySymbol = match['symbol']!;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Appearance',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                        icon: Icon(Icons.brightness_auto_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode_outlined),
                      ),
                    ],
                    selected: {_themeMode},
                    onSelectionChanged: (s) {
                      setState(() => _themeMode = s.first);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Settings'),
          ),
          const SizedBox(height: 24),
          Text(
            'Data Management',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('Project Details'),
                  subtitle: const Text(
                    'Domain, problem, solution, outcome & amount paid',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ProjectDetailsScreen(store: widget.store),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.help_outline_rounded),
                  title: const Text('How to donate items'),
                  subtitle: const Text('Open the Donara welcome guide'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (ctx) => WelcomeScreen(
                          onGetStarted: () => Navigator.pop(ctx),
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore_rounded),
                  title: const Text('Reset to sample data'),
                  subtitle: const Text(
                    'Restore demo campaigns, donors, and donations',
                  ),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Reset sample data?'),
                        content: const Text(
                          'This replaces current records with the default Donara demo dataset.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) {
                      await widget.store.resetToSampleData();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Sample data restored.'),
                          ),
                        );
                      }
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.delete_forever_outlined, color: cs.error),
                  title: Text(
                    'Clear all records',
                    style: TextStyle(color: cs.error),
                  ),
                  subtitle: const Text(
                    'Delete all campaigns, donors, and donations',
                  ),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Clear all data?'),
                        content: const Text(
                          'This action cannot be undone. All local records will be erased.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: cs.error,
                            ),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Clear All'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) {
                      await widget.store.clearAllData();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('All local records cleared.'),
                          ),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'Donara v1.0.0 • Offline-first Donation Manager',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
