import 'package:material_ui/material_ui.dart';

import '../models/donation.dart';
import '../state/donara_store.dart';
import '../utils/formatters.dart';
import 'donors_screen.dart';

Future<void> showAddDonationSheet(
  BuildContext context, {
  required DonaraStore store,
  Donation? existing,
  String? presetCampaignId,
  String? presetDonorId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _AddDonationSheet(
      store: store,
      existing: existing,
      presetCampaignId: presetCampaignId,
      presetDonorId: presetDonorId,
    ),
  );
}

class _AddDonationSheet extends StatefulWidget {
  final DonaraStore store;
  final Donation? existing;
  final String? presetCampaignId;
  final String? presetDonorId;

  const _AddDonationSheet({
    required this.store,
    this.existing,
    this.presetCampaignId,
    this.presetDonorId,
  });

  @override
  State<_AddDonationSheet> createState() => _AddDonationSheetState();
}

class _AddDonationSheetState extends State<_AddDonationSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountCtrl;
  late final TextEditingController _notesCtrl;

  String? _selectedDonorId;
  String? _selectedCampaignId;
  late PaymentMethod _paymentMethod;
  late DonationStatus _status;
  late DateTime _date;
  late bool _isRecurring;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _amountCtrl = TextEditingController(
      text: e != null ? e.amount.toStringAsFixed(0) : '',
    );
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _selectedDonorId = e?.donorId ??
        widget.presetDonorId ??
        (widget.store.donors.isNotEmpty ? widget.store.donors.first.id : null);
    _selectedCampaignId = e?.campaignId ??
        widget.presetCampaignId ??
        (widget.store.campaigns.isNotEmpty
            ? widget.store.campaigns.first.id
            : null);
    _paymentMethod = e?.paymentMethod ?? PaymentMethod.upi;
    _status = e?.status ?? DonationStatus.completed;
    _date = e?.date ?? DateTime.now();
    _isRecurring = e?.isRecurring ?? false;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDonorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add or select a donor first.')),
      );
      return;
    }

    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    final campaignId = _selectedCampaignId ?? '';
    final existing = widget.existing;

    if (existing != null) {
      await widget.store.updateDonation(
        existing.copyWith(
          donorId: _selectedDonorId,
          campaignId: campaignId,
          amount: amount,
          date: _date,
          paymentMethod: _paymentMethod,
          status: _status,
          isRecurring: _isRecurring,
          notes: _notesCtrl.text.trim(),
        ),
      );
    } else {
      await widget.store.addDonation(
        Donation(
          id: Formatters.generateId('don'),
          receiptNumber: widget.store.nextReceiptNumber(),
          donorId: _selectedDonorId!,
          campaignId: campaignId,
          amount: amount,
          date: _date,
          paymentMethod: _paymentMethod,
          status: _status,
          isRecurring: _isRecurring,
          notes: _notesCtrl.text.trim(),
        ),
      );
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isEdit = widget.existing != null;
    final donors = widget.store.donors;
    final campaigns = widget.store.campaigns;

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
                isEdit ? 'Edit Donation' : 'Record Donation',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Amount (${widget.store.settings.currencySymbol})',
                  hintText: '5000',
                  prefixIcon: const Icon(Icons.volunteer_activism_outlined),
                ),
                validator: (v) {
                  final parsed = double.tryParse(v?.trim() ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: donors.any((d) => d.id == _selectedDonorId)
                          ? _selectedDonorId
                          : null,
                      decoration: const InputDecoration(labelText: 'Donor'),
                      items: donors
                          .map(
                            (d) => DropdownMenuItem(
                              value: d.id,
                              child: Text(
                                d.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _selectedDonorId = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Quick add donor',
                    onPressed: () async {
                      await showDonorFormSheet(context, store: widget.store);
                      if (mounted && widget.store.donors.isNotEmpty) {
                        setState(() {
                          _selectedDonorId = widget.store.donors.first.id;
                        });
                      }
                    },
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue:
                    campaigns.any((c) => c.id == _selectedCampaignId)
                        ? _selectedCampaignId
                        : null,
                decoration: const InputDecoration(labelText: 'Campaign'),
                items: [
                  ...campaigns.map(
                    (c) => DropdownMenuItem(
                      value: c.id,
                      child: Text(
                        c.title,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _selectedCampaignId = v),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<PaymentMethod>(
                      initialValue: _paymentMethod,
                      decoration: const InputDecoration(labelText: 'Method'),
                      items: PaymentMethod.values
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(m.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _paymentMethod = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<DonationStatus>(
                      initialValue: _status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: DonationStatus.values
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
                ],
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Donation Date',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(Formatters.date(_date)),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Recurring donation'),
                subtitle: const Text('Mark as a repeat/monthly pledge'),
                value: _isRecurring,
                onChanged: (v) => setState(() => _isRecurring = v),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Reference ID, dedication, or remarks',
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(isEdit ? 'Save Changes' : 'Save & Generate Receipt'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
