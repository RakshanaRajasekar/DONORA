import 'package:material_ui/material_ui.dart';

import '../widgets/donara_logo.dart';

class WelcomeScreen extends StatefulWidget {
  final VoidCallback onGetStarted;

  const WelcomeScreen({
    super.key,
    required this.onGetStarted,
  });

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _pageCtrl = PageController();
  int _currentPage = 0;

  static const _totalPages = 5;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < _totalPages - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onGetStarted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isLast = _currentPage == _totalPages - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with brand label & skip button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
              child: Row(
                children: [
                  const DonaraLogo(size: 32, showGlow: false),
                  const SizedBox(width: 8),
                  Text(
                    'Donara',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const Spacer(),
                  if (!isLast)
                    TextButton(
                      onPressed: widget.onGetStarted,
                      child: const Text('Skip'),
                    ),
                ],
              ),
            ),

            // Carousel pages
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                onPageChanged: (index) => setState(() => _currentPage = index),
                children: const [
                  _IntroSlide(),
                  _DonateItemsSlide(),
                  _RequestDonationSlide(),
                  _HelpCommunitySlide(),
                  _ImpactSlide(),
                ],
              ),
            ),

            // Bottom indicator dots & CTA button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
              child: Row(
                children: [
                  Row(
                    children: List.generate(_totalPages, (index) {
                      final active = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        margin: const EdgeInsets.only(right: 6),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? cs.primary : cs.outlineVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      );
                    }),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _next,
                    icon: Icon(
                      isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
                      size: 18,
                    ),
                    label: Text(isLast ? 'Get Started' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroSlide extends StatelessWidget {
  const _IntroSlide();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF042F2E),
                  Color(0xFF0F766E),
                  Color(0xFF14B8A6),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                const DonaraLogo(size: 98),
                const SizedBox(height: 18),
                const Text(
                  'Give, Request &\nLift Your Community',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Donara connects generous donors, people in need, and local volunteers in one simple, transparent space.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Colors.white.withValues(alpha: 0.88),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _QuickHighlight(
            icon: Icons.volunteer_activism_outlined,
            color: Color(0xFF0F766E),
            title: 'Donate Items or Funds',
            subtitle: 'Share clothes, food, books, medical supplies, or money.',
          ),
          const SizedBox(height: 12),
          const _QuickHighlight(
            icon: Icons.handshake_outlined,
            color: Color(0xFF2563EB),
            title: 'Request Donations Safely',
            subtitle: 'Submit verified needs for families, schools, or shelters.',
          ),
          const SizedBox(height: 12),
          _QuickHighlight(
            icon: Icons.groups_outlined,
            color: cs.secondary,
            title: 'Help Your Community',
            subtitle: 'Volunteer, host local drives, and spread trusted campaigns.',
          ),
        ],
      ),
    );
  }
}

class _DonateItemsSlide extends StatelessWidget {
  const _DonateItemsSlide();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = const [
      (Icons.restaurant_rounded, 'Food', 'Sealed, non-perishable', Color(0xFFD97706)),
      (Icons.checkroom_rounded, 'Clothes', 'Clean, gently worn', Color(0xFF0F766E)),
      (Icons.menu_book_rounded, 'Books', 'Storybooks & textbooks', Color(0xFF2563EB)),
      (Icons.school_rounded, 'Educational Materials', 'Notebooks, bags, pens', Color(0xFF4F46E5)),
      (Icons.weekend_rounded, 'Household Items', 'Blankets & cookware', Color(0xFF15803D)),
      (Icons.medical_services_rounded, 'Medical Supplies', 'First-aid & hygiene', Color(0xFFDC2626)),
      (Icons.category_rounded, 'Others', 'Toys & daily essentials', Color(0xFF7C3AED)),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How to Donate\nItems & Essentials',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pick a category, pack clean usable items, choose drop-off or pickup, and save your official receipt.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
            ),
            itemBuilder: (context, index) {
              final (icon, title, subtitle, color) = items[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, size: 22, color: color),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0F766E).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF0F766E).withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: Color(0xFF0F766E),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Tip: Label boxes by category and check expiry dates on food or medicine before donating.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestDonationSlide extends StatelessWidget {
  const _RequestDonationSlide();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final steps = const [
      (
        '1',
        'Choose What You Need',
        'Select items or emergency support such as food kits, school supplies, medicine, or clothing.',
        Icons.inventory_2_outlined,
        Color(0xFF2563EB),
      ),
      (
        '2',
        'Create a Clear Request',
        'Specify quantities, urgency, location, and how the items will help your family, school, or shelter.',
        Icons.edit_note_rounded,
        Color(0xFF0F766E),
      ),
      (
        '3',
        'Quick Verification',
        'Local coordinators verify each request so donors can contribute with trust and dignity.',
        Icons.verified_user_outlined,
        Color(0xFFD97706),
      ),
      (
        '4',
        'Receive & Confirm',
        'Arrange pickup or delivery and mark items received so donors see the direct impact they made.',
        Icons.check_circle_outline_rounded,
        Color(0xFF15803D),
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How to Request\na Donation',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Asking for help is safe, respectful, and transparent for individuals, NGOs, and community groups.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 18),
          ...steps.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: s.$5.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(s.$4, color: s.$5, size: 21),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Step ${s.$1} • ${s.$2}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.$3,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: cs.onSurfaceVariant,
                                    height: 1.35,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpCommunitySlide extends StatelessWidget {
  const _HelpCommunitySlide();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final actions = const [
      (
        Icons.campaign_rounded,
        'Launch a Local Drive',
        'Start a focused campaign for your neighborhood, campus, or workplace with clear goals and deadlines.',
        Color(0xFF0F766E),
      ),
      (
        Icons.local_shipping_rounded,
        'Volunteer for Pickups',
        'Help sort, pack, and transport donated items between donors and verified community centers.',
        Color(0xFF2563EB),
      ),
      (
        Icons.autorenew_rounded,
        'Pledge Recurring Support',
        'Set up regular monthly gifts for food kitchens, scholarships, or mobile health clinics.',
        Color(0xFFD97706),
      ),
      (
        Icons.share_rounded,
        'Amplify Urgent Needs',
        'Share active campaigns and verified donation requests with friends so goals get funded faster.',
        Color(0xFF7C3AED),
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How You Can Help\nYour Community',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Even small actions create lasting impact when a whole neighborhood pulls together.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 18),
          ...actions.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: a.$4.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(a.$1, color: a.$4, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a.$2,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              a.$3,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: cs.onSurfaceVariant,
                                    height: 1.35,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImpactSlide extends StatelessWidget {
  const _ImpactSlide();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: cs.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.volunteer_activism_rounded,
                    size: 46,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Track Every Gift\nWith Confidence',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        height: 1.2,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Follow campaign progress, manage donor directories, generate official receipts, and export CSV reports anytime.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.4,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Row(
            children: [
              Expanded(
                child: _MiniStatBadge(
                  value: '100%',
                  label: 'Transparent\nReceipts',
                  color: Color(0xFF0F766E),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _MiniStatBadge(
                  value: '2 min',
                  label: 'Quick Gift\nRecording',
                  color: Color(0xFFD97706),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _MiniStatBadge(
                  value: 'Offline',
                  label: 'Always\nAccessible',
                  color: Color(0xFF2563EB),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'Ready to make a difference today?',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap "Get Started" to sign in or create your Donara account.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _QuickHighlight extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _QuickHighlight({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 22, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                ),
              ),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniStatBadge extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _MiniStatBadge({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}
