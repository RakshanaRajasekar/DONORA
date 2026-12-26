import 'package:material_ui/material_ui.dart';

import '../models/campaign.dart';
import '../state/donara_store.dart';
import '../utils/formatters.dart';
import '../widgets/campaign_progress_card.dart';
import '../widgets/empty_state.dart';
import 'campaign_detail_screen.dart';

class CampaignsScreen extends StatefulWidget {
  final DonaraStore store;
  const CampaignsScreen({super.key, required this.store});

  @override
  State<CampaignsScreen> createState() => _CampaignsScreenState();
}

class _CampaignsScreenState extends State<CampaignsScreen> {
  String _query = '';
  CampaignStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final campaigns = widget.store.campaigns.where((c) {
      if (_statusFilter != null && c.status != _statusFilter) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        return c.title.toLowerCase().contains(q) ||
            c.category.label.toLowerCase().contains(q) ||
            c.description.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campaigns'),
        actions: [
          IconButton(
            tooltip: 'New Campaign',
            onPressed: () =>
                showCampaignFormSheet(context, store: widget.store),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search campaigns...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (val) => setState(() => _query = val),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _statusFilter == null,
                  onSelected: (_) => setState(() => _statusFilter = null),
                ),
                const SizedBox(width: 8),
                ...CampaignStatus.values.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(s.label),
                      selected: _statusFilter == s,
                      onSelected: (_) => setState(() => _statusFilter = s),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: campaigns.isEmpty
                ? EmptyState(
                    icon: Icons.campaign_outlined,
                    title: 'No matching campaigns',
                    subtitle: _query.isEmpty
                        ? 'Create a campaign to start raising funds.'
                        : 'Try adjusting your search or filter.',
                    actionLabel: 'New Campaign',
                    onAction: () =>
                        showCampaignFormSheet(context, store: widget.store),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                    itemCount: campaigns.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) {
                      final campaign = campaigns[i];
                      return CampaignProgressCard(
                        campaign: campaign,
                        store: widget.store,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => CampaignDetailScreen(
                                campaignId: campaign.id,
                                store: widget.store,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

Future<void> showCampaignFormSheet(
  BuildContext context, {
  required DonaraStore store,
  Campaign? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _CampaignFormSheet(store: store, existing: existing),
  );
}

class _CampaignFormSheet extends StatefulWidget {
  final DonaraStore store;
  final Campaign? existing;

  const _CampaignFormSheet({required this.store, this.existing});

  @override
  State<_CampaignFormSheet> createState() => _CampaignFormSheetState();
}

class _CampaignFormSheetState extends State<_CampaignFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _goalCtrl;
  late CampaignCategory _category;
  late CampaignStatus _status;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _goalCtrl = TextEditingController(
      text: e != null ? e.goalAmount.toStringAsFixed(0) : '',
    );
    _category = e?.category ?? CampaignCategory.community;
    _status = e?.status ?? CampaignStatus.active;
    _endDate = e?.endDate ?? DateTime.now().add(const Duration(days: 60));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _goalCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final goal = double.tryParse(_goalCtrl.text.trim()) ?? 0;
    final existing = widget.existing;

    if (existing != null) {
      await widget.store.updateCampaign(
        existing.copyWith(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          category: _category,
          status: _status,
          goalAmount: goal,
          endDate: _endDate,
        ),
      );
    } else {
      await widget.store.addCampaign(
        Campaign(
          id: Formatters.generateId('cmp'),
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          category: _category,
          status: _status,
          goalAmount: goal,
          startDate: DateTime.now(),
          endDate: _endDate,
        ),
      );
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isEdit = widget.existing != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEdit ? 'Edit Campaign' : 'Create Campaign',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Campaign Title',
                  hintText: 'e.g. Clean Water Drive',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _goalCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText:
                      'Goal Amount (${widget.store.settings.currencySymbol})',
                  hintText: '100000',
                ),
                validator: (v) {
                  final parsed = double.tryParse(v?.trim() ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid positive goal';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<CampaignCategory>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: CampaignCategory.values
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Row(
                          children: [
                            Icon(c.icon, size: 18, color: c.color),
                            const SizedBox(width: 8),
                            Text(c.label),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<CampaignStatus>(
                      initialValue: _status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: CampaignStatus.values
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _status = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: _pickEndDate,
                      borderRadius: BorderRadius.circular(14),
                      child: InputDecorator(
                        decoration:
                            const InputDecoration(labelText: 'Target End Date'),
                        child: Text(Formatters.date(_endDate)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe the mission and impact...',
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _save,
                child: Text(isEdit ? 'Save Changes' : 'Create Campaign'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
