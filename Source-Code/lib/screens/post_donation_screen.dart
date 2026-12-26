import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/campaign.dart';
import '../models/donation_post.dart';
import '../state/donara_store.dart';
import '../utils/formatters.dart';

class PostDonationScreen extends StatefulWidget {
  final DonaraStore store;
  final String defaultDonorName;

  const PostDonationScreen({
    super.key,
    required this.store,
    this.defaultDonorName = '',
  });

  @override
  State<PostDonationScreen> createState() => _PostDonationScreenState();
}

class _PostDonationScreenState extends State<PostDonationScreen> {
  static const int _maxPhotos = 5;

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  final _titleCtrl = TextEditingController();
  late final TextEditingController _donorCtrl;
  final _quantityCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  CampaignCategory _category = CampaignCategory.food;
  ItemCondition _condition = ItemCondition.gentlyUsed;
  bool _pickupAvailable = true;
  bool _saving = false;
  final List<String> _photoPaths = [];

  @override
  void initState() {
    super.initState();
    _donorCtrl = TextEditingController(
      text: widget.defaultDonorName.isNotEmpty
          ? widget.defaultDonorName
          : 'Donara Member',
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _donorCtrl.dispose();
    _quantityCtrl.dispose();
    _locationCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _showPhotoSourceSheet() async {
    if (_photoPaths.length >= _maxPhotos) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum $_maxPhotos photos allowed per donation post.'),
        ),
      );
      return;
    }

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a Photo'),
              subtitle: const Text('Use device camera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              subtitle: const Text('Select existing item photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (source == null) return;
    await _pickImage(source);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 82,
      );
      if (picked != null && mounted) {
        setState(() {
          _photoPaths.add(picked.path);
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not pick photo: $e')),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final post = DonationPost(
      id: Formatters.generateId('pst'),
      title: _titleCtrl.text.trim(),
      donorName: _donorCtrl.text.trim(),
      category: _category,
      condition: _condition,
      description: _descCtrl.text.trim(),
      quantity: _quantityCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      photoPaths: List.unmodifiable(_photoPaths),
      pickupAvailable: _pickupAvailable,
      status: PostStatus.available,
      createdAt: DateTime.now(),
    );

    await widget.store.addDonationPost(post);

    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context, true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Donation posted: "${post.title}"')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Donation'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            // Photos Section
            Row(
              children: [
                Text(
                  'Donation Photos',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const Spacer(),
                Text(
                  '${_photoPaths.length} / $_maxPhotos',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 112,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  // Add photo tile
                  Material(
                    color: cs.primaryContainer.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: _showPhotoSourceSheet,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 108,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: cs.primary.withValues(alpha: 0.45),
                            width: 1.4,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo_outlined,
                              color: cs.primary,
                              size: 28,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Add Photo',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: cs.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Selected photo thumbnails
                  ..._photoPaths.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final path = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.file(
                              File(path),
                              width: 108,
                              height: 112,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                width: 108,
                                height: 112,
                                color: cs.surfaceContainerHighest,
                                child: const Icon(Icons.broken_image_outlined),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () {
                                setState(() => _photoPaths.removeAt(idx));
                              },
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Clear photos help recipients and volunteers verify items faster.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 18),

            // Item Details Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Item Details',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _titleCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Donation Title',
                        hintText: 'e.g. Clean Winter Blankets',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter a title for your donation'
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
                      'Condition',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ItemCondition.values
                          .map(
                            (cond) => ChoiceChip(
                              label: Text(cond.label),
                              selected: _condition == cond,
                              onSelected: (_) =>
                                  setState(() => _condition = cond),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _quantityCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                        hintText: 'e.g. 10 kg, 25 books, 3 boxes',
                        prefixIcon: Icon(Icons.inventory_2_outlined),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter the quantity'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _locationCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Pickup / Drop-off Location',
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
                            'Include item condition, expiry dates (for food/medicine), or pickup notes...',
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => (v == null || v.trim().length < 6)
                          ? 'Enter a short description'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _donorCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Posted By',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Pickup available'),
                      subtitle: const Text(
                        'Allow volunteers or recipients to collect items',
                      ),
                      value: _pickupAvailable,
                      onChanged: (v) => setState(() => _pickupAvailable = v),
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
                  : const Icon(Icons.publish_rounded),
              label: Text(_saving ? 'Posting...' : 'Publish Donation Post'),
            ),
          ],
        ),
      ),
    );
  }
}
