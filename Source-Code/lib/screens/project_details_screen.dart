import 'package:material_ui/material_ui.dart';

import '../state/donara_store.dart';
import '../widgets/donara_logo.dart';

class ProjectDetailsScreen extends StatelessWidget {
  final DonaraStore store;

  const ProjectDetailsScreen({
    super.key,
    required this.store,
  });

  Future<void> _editAmountPaid(BuildContext context) async {
    final amountCtrl = TextEditingController(
      text: store.settings.projectAmountPaid > 0
          ? store.settings.projectAmountPaid.toStringAsFixed(0)
          : '',
    );
    final noteCtrl = TextEditingController(
      text: store.settings.projectPaymentNote == 'Not yet recorded'
          ? ''
          : store.settings.projectPaymentNote,
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Amount Paid'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Amount Paid (${store.settings.currencySymbol})',
                hintText: '0',
                prefixIcon: const Icon(Icons.payments_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Payment Note / Reference',
                hintText: 'e.g. Paid via UPI / Bank Transfer',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true) {
      final parsed = double.tryParse(amountCtrl.text.trim()) ?? 0;
      final note = noteCtrl.text.trim();
      await store.updateSettings(
        store.settings.copyWith(
          projectAmountPaid: parsed < 0 ? 0 : parsed,
          projectPaymentNote: note.isEmpty ? 'Recorded' : note,
        ),
      );
    }

    amountCtrl.dispose();
    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final settings = store.settings;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Project Details'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              // Project Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [cs.primary, const Color(0xFF115E59)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    const DonaraLogo(size: 62, showGlow: false),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Donara',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Android Donation Management App',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Text(
                              'Flutter & Dart • Material 3 • v1.0.0',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 1. Domain
              const _DetailSectionCard(
                icon: Icons.category_outlined,
                accent: Color(0xFF0F766E),
                title: 'Domain',
                children: [
                  Text(
                    'Non-Profit Technology, Social Impact & Donation Management',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Covers charity fundraising, essential item donations (food, clothes, books, medical supplies), beneficiary request coordination, donor relationship management, and transparent impact reporting.',
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 2. Problem Description
              const _DetailSectionCard(
                icon: Icons.report_problem_outlined,
                accent: Color(0xFFDC2626),
                title: 'Problem Description',
                children: [
                  _BulletPoint(
                    text:
                        'Donation records for funds and essential items are often tracked manually in notebooks or scattered spreadsheets, causing errors and missing receipts.',
                  ),
                  _BulletPoint(
                    text:
                        'Donors lack visibility into campaign progress, urgency of community requests, and how their contributions are utilized.',
                  ),
                  _BulletPoint(
                    text:
                        'Individuals, schools, and shelters struggle to publish structured, verified donation requests quickly during urgent needs.',
                  ),
                  _BulletPoint(
                    text:
                        'Many local NGOs operate in low-connectivity environments and need secure, offline-first mobile management without complex backend costs.',
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 3. Solution
              const _DetailSectionCard(
                icon: Icons.lightbulb_outline_rounded,
                accent: Color(0xFF2563EB),
                title: 'Solution',
                children: [
                  _BulletPoint(
                    text:
                        'Centralized Flutter Android app with offline-first persistence via SharedPreferences for campaigns, donors, donations, and requests.',
                  ),
                  _BulletPoint(
                    text:
                        'Secure registration and sign-in with salted, key-stretched SHA-256 password hashing, brute-force lockout guard, and phone OTP login.',
                  ),
                  _BulletPoint(
                    text:
                        'Interactive home dashboard featuring live search, category filtering, active campaign progress bars, and real-time donation requests.',
                  ),
                  _BulletPoint(
                    text:
                        'Instant copyable official receipts (DNR-YYYY-XXXX), 6-month analytics charts, category/payment breakdowns, and one-tap CSV ledger export.',
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 4. Application Outcome & Use
              _DetailSectionCard(
                icon: Icons.trending_up_rounded,
                accent: const Color(0xFF15803D),
                title: 'Application Outcome & Use',
                children: [
                  const Text(
                    'Primary Users & Use Cases',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const _BulletPoint(
                    text:
                        'NGOs & Charities: Manage campaigns, donors, item/fund donations, and generate instant receipts.',
                  ),
                  const _BulletPoint(
                    text:
                        'Donors & Volunteers: Discover urgent community requests by category, contribute items or funds, and track lifetime giving.',
                  ),
                  const _BulletPoint(
                    text:
                        'Shelters & Schools: Submit clear donation requests with urgency levels, quantities, and locations.',
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _MiniOutcome(
                          value: store.formatCompact(store.totalCollected),
                          label: 'Total Raised',
                        ),
                        _MiniOutcome(
                          value: '${store.campaigns.length}',
                          label: 'Campaigns',
                        ),
                        _MiniOutcome(
                          value: '${store.openRequestCount}',
                          label: 'Open Requests',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 5. Amount Paid
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD97706)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.payments_outlined,
                              size: 20,
                              color: Color(0xFFD97706),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Amount Paid',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _editAmountPaid(context),
                            icon: const Icon(Icons.edit_outlined, size: 17),
                            label: const Text('Edit'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD97706)
                              .withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFD97706)
                                .withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              store.formatAmount(settings.projectAmountPaid),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: const Color(0xFFB45309),
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Status: ${settings.projectAmountPaid > 0 ? 'Paid' : 'Pending / Not Recorded'} • ${settings.currencyCode}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Note: ${settings.projectPaymentNote}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Total Donations Collected (in-app ledger): ${store.formatAmount(store.totalCollected)}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailSectionCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final List<Widget> children;

  const _DetailSectionCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 20, color: accent),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String text;
  const _BulletPoint({required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: cs.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.38,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniOutcome extends StatelessWidget {
  final String value;
  final String label;
  const _MiniOutcome({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: cs.primary,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
