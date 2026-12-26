import 'package:material_ui/material_ui.dart';

import '../models/campaign.dart';
import '../models/donation_request.dart';
import '../state/donara_store.dart';
import '../utils/formatters.dart';

class RequestDonationScreen extends StatefulWidget {
  final DonaraStore store;
  final String defaultRequester;

  const RequestDonationScreen({
    super.key,
    required this.store,
    this.defaultRequester = '',
  });

  @override
  State<RequestDonationScreen> createState() => _RequestDonationScreenState();
}

class _RequestDonationScreenState extends State<RequestDonationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  late final TextEditingController _requesterCtrl;
  final _quantityCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  CampaignCategory _category = CampaignCategory.food;
  RequestUrgency _urgency = RequestUrgency.medium;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _requesterCtrl = TextEditingController(text: widget.defaultRequester);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _requesterCtrl.dispose();
    _quantityCtrl.dispose();
    _locationCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final request = DonationRequest(
      id: Formatters.generateId('req'),
      title: _titleCtrl.text.trim(),
      requesterName: _requesterCtrl.text.trim(),
      category: _category,
      quantityNeeded: _quantityCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      urgency: _urgency,
      status: RequestStatus.open,
      createdAt: DateTime.now(),
    );

    await widget.store.addRequest(request);

    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context, true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Request submitted: "${request.title}"')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Donation'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            // Guidance banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cs.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: cs.primary.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.handshake_outlined,
                      color: cs.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Describe your need clearly with accurate quantities and location so local donors and volunteers can respond quickly.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Form card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Request Details',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _titleCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'What Do You Need?',
                        hintText: 'e.g. Dry Ration Kits, School Bags',
                        prefixIcon: Icon(Icons.volunteer_activism_outlined),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter the donation need'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<CampaignCategory>(
                      initialValue: _category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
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
                    const SizedBox(height: 14),
                    Text(
                      'Urgency Level',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: RequestUrgency.values
                          .map(
                            (u) => ChoiceChip(
                              label: Text(u.label),
                              selected: _urgency == u,
                              selectedColor: u.color.withValues(alpha: 0.2),
                              labelStyle: TextStyle(
                                color: _urgency == u ? u.color : null,
                                fontWeight: _urgency == u
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                              ),
                              onSelected: (_) => setState(() => _urgency = u),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _quantityCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Quantity Needed',
                        hintText: 'e.g. 40 family kits, 60 notebooks',
                        prefixIcon: Icon(Icons.inventory_2_outlined),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter the quantity needed'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _locationCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Delivery / Pickup Location',
                        hintText: 'Area, City or Landmark',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter a location'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText:
                            'Explain who these items will support, preferred drop-off times, and any specific requirements...',
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => (v == null || v.trim().length < 6)
                          ? 'Enter a short description'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _requesterCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Requester / Organization Name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter requester name'
                          : null,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            FilledButton.icon(
              onPressed: _saving ? null : _submit,
              icon: _saving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(_saving ? 'Submitting...' : 'Submit Donation Request'),
            ),
          ],
        ),
      ),
    );
  }
}
