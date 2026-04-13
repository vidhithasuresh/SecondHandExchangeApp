import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import 'app_state.dart';
import 'main.dart';

/// Sustainability badge options shown on listings.
const List<String> kSustainabilityBadges = [
  'Pre-loved',
  'Campus reuse',
  'Zero waste',
  'Textbook save',
];

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _phone = TextEditingController();
  final _branch = TextEditingController();
  int _quantity = 1;
  String? _imagePath;
  final Set<String> _badges = {kSustainabilityBadges.first};

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _phone.dispose();
    _branch.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    final picker = ImagePicker();
    final x = await picker.pickImage(source: source, imageQuality: 85);
    if (x == null) return;
    final docs = await getApplicationDocumentsDirectory();
    final destName =
        '${AppState.uuid.v4()}_${x.name.isNotEmpty ? x.name : 'photo.jpg'}';
    final dest = File('${docs.path}${Platform.pathSeparator}$destName');
    await File(x.path).copy(dest.path);
    setState(() => _imagePath = dest.path);
  }

  Future<void> _showSourceSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_rounded),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(ctx);
                _pick(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pick(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      _toast('Please enter a product name.');
      return;
    }
    if (_phone.text.trim().isEmpty) {
      _toast('Please enter a phone number.');
      return;
    }
    if (_branch.text.trim().isEmpty) {
      _toast('Please enter your branch.');
      return;
    }
    if (_imagePath == null) {
      _toast('Please add a photo.');
      return;
    }

    final seller = context.read<AppState>().currentUserEmail;
    if (seller == null) return;

    final product = Product(
      id: AppState.uuid.v4(),
      name: name,
      description: _description.text.trim(),
      quantity: _quantity,
      phone: _phone.text.trim(),
      branch: _branch.text.trim(),
      sellerEmail: seller,
      imagePath: _imagePath,
      badges: _badges.toList(),
    );

    await context.read<AppState>().addProduct(product);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Listing published!')),
    );
  }

  void _toast(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New listing'),
        backgroundColor: AppColors.emerald,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          GestureDetector(
            onTap: _showSourceSheet,
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: _imagePath != null && File(_imagePath!).existsSync()
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.file(
                            File(_imagePath!),
                            fit: BoxFit.cover,
                          ),
                          Container(
                            alignment: Alignment.center,
                            color: Colors.black.withValues(alpha: 0.35),
                            child: const Text(
                              'Tap to change photo',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Container(
                        color: const Color(0xFFE2E8F0),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_rounded,
                              size: 56,
                              color: AppColors.slateLight,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Tap to add photo (camera or gallery)',
                              style: TextStyle(
                                color: AppColors.slateLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Product name',
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _description,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Description',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Quantity',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.slate,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.emerald.withValues(alpha: 0.15),
                  foregroundColor: AppColors.emeraldDark,
                ),
                onPressed: _quantity > 1
                    ? () => setState(() => _quantity--)
                    : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  '$_quantity',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.slate,
                  ),
                ),
              ),
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.emerald.withValues(alpha: 0.15),
                  foregroundColor: AppColors.emeraldDark,
                ),
                onPressed: _quantity < 999
                    ? () => setState(() => _quantity++)
                    : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone number',
              prefixIcon: Icon(Icons.phone_rounded),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _branch,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Branch',
              hintText: 'e.g. Computer Science — Year 2',
              prefixIcon: Icon(Icons.school_rounded),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Sustainability badges',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.slate,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final b in kSustainabilityBadges)
                FilterChip(
                  label: Text(b),
                  selected: _badges.contains(b),
                  onSelected: (sel) {
                    setState(() {
                      if (sel) {
                        _badges.add(b);
                      } else {
                        if (_badges.length > 1) _badges.remove(b);
                      }
                    });
                  },
                  selectedColor: AppColors.emerald.withValues(alpha: 0.2),
                  checkmarkColor: AppColors.emeraldDark,
                ),
            ],
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _submit,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.emerald,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              'Publish listing',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
