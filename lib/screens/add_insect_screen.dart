import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../services/insect_service.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../widgets/eco_text_field.dart';
import '../widgets/eco_button.dart';

class AddInsectScreen extends StatefulWidget {
  const AddInsectScreen({super.key});

  @override
  State<AddInsectScreen> createState() => _AddInsectScreenState();
}

class _AddInsectScreenState extends State<AddInsectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _sciNameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _habitatCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();

  String _selectedType = 'Beetle';
  String _selectedCategory = 'Neutral';
  File? _imageFile;
  bool _loading = false;

  final _types = [
    'Beetle', 'Butterfly', 'Bee', 'Ant', 'Dragonfly',
    'Moth', 'Grasshopper', 'Fly', 'Spider', 'Other'
  ];
  final _categories = ['Beneficial', 'Harmful', 'Neutral'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _sciNameCtrl.dispose();
    _descCtrl.dispose();
    _habitatCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final auth = context.read<AuthService>();
      final tags = _tagsCtrl.text.isNotEmpty
          ? _tagsCtrl.text.split(',').map((t) => t.trim()).toList()
          : <String>[];

      await context.read<InsectService>().addInsect(
            name: _nameCtrl.text.trim(),
            scientificName: _sciNameCtrl.text.trim(),
            type: _selectedType,
            category: _selectedCategory,
            description: _descCtrl.text.trim(),
            habitat: _habitatCtrl.text.trim(),
            addedBy: auth.currentUser?.uid ?? '',
            imageFile: _imageFile,
            tags: tags,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Insect added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.softCream,
      appBar: AppBar(
        title: const Text('Add New Insect'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Image picker
            GestureDetector(
              onTap: _showImageSourceDialog,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.primaryGreen.withOpacity(0.3),
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: _imageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(_imageFile!, fit: BoxFit.cover),
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(Icons.edit,
                                    color: Colors.white, size: 18),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined,
                              size: 52,
                              color: AppTheme.primaryGreen.withOpacity(0.6)),
                          const SizedBox(height: 10),
                          Text('Tap to add insect photo',
                              style: GoogleFonts.nunito(
                                  color: Colors.black54, fontSize: 15)),
                          Text('Camera or Gallery',
                              style: GoogleFonts.nunito(
                                  color: Colors.black38, fontSize: 12)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 20),

            // Basic info
            _sectionLabel('Basic Information'),
            const SizedBox(height: 10),
            EcoTextField(
              controller: _nameCtrl,
              label: 'Common Name *',
              hint: 'e.g. Monarch Butterfly',
              prefixIcon: Icons.bug_report_outlined,
              validator: (v) => v!.isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 14),
            EcoTextField(
              controller: _sciNameCtrl,
              label: 'Scientific Name',
              hint: 'e.g. Danaus plexippus',
              prefixIcon: Icons.science_outlined,
            ),
            const SizedBox(height: 20),

            // Type dropdown
            _sectionLabel('Classification'),
            const SizedBox(height: 10),
            _buildDropdown(
              label: 'Insect Type',
              value: _selectedType,
              items: _types,
              icon: Icons.category_outlined,
              onChanged: (v) => setState(() => _selectedType = v!),
            ),
            const SizedBox(height: 14),

            // Category selection
            Text('Category *',
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.darkBrown,
                    fontSize: 14)),
            const SizedBox(height: 8),
            Row(
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                final color = cat == 'Beneficial'
                    ? Colors.green
                    : cat == 'Harmful'
                        ? Colors.red
                        : Colors.grey;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => setState(() => _selectedCategory = cat),
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? color.withOpacity(0.15)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? color : Colors.grey.shade300,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              cat == 'Beneficial'
                                  ? '🐝'
                                  : cat == 'Harmful'
                                      ? '🦟'
                                      : '🐛',
                              style: const TextStyle(fontSize: 22),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              cat,
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isSelected ? color : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Additional details
            _sectionLabel('Additional Details'),
            const SizedBox(height: 10),
            EcoTextField(
              controller: _habitatCtrl,
              label: 'Habitat',
              hint: 'e.g. Gardens, Forests, Grasslands',
              prefixIcon: Icons.forest_outlined,
            ),
            const SizedBox(height: 14),
            EcoTextField(
              controller: _descCtrl,
              label: 'Description *',
              hint: 'Describe the insect, its behavior, role in environment...',
              prefixIcon: Icons.description_outlined,
              maxLines: 5,
              validator: (v) =>
                  v!.isEmpty ? 'Description is required' : null,
            ),
            const SizedBox(height: 14),
            EcoTextField(
              controller: _tagsCtrl,
              label: 'Tags (optional)',
              hint: 'pollinator, pest, nocturnal (comma-separated)',
              prefixIcon: Icons.label_outline,
            ),
            const SizedBox(height: 28),

            EcoButton(
              label: 'Add Insect to Database',
              icon: Icons.save_outlined,
              onPressed: _loading ? null : _submit,
              loading: _loading,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.playfairDisplay(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppTheme.darkBrown,
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required IconData icon,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.primaryGreen),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppTheme.primaryGreen, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      items: items
          .map((item) => DropdownMenuItem(
                value: item,
                child: Text(item, style: GoogleFonts.nunito()),
              ))
          .toList(),
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Choose Image Source',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE8F5E9),
                child: Icon(Icons.camera_alt_outlined,
                    color: AppTheme.primaryGreen),
              ),
              title:
                  Text('Camera', style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
              subtitle: Text('Take a photo', style: GoogleFonts.nunito()),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE3F2FD),
                child: Icon(Icons.photo_library_outlined,
                    color: Colors.blue),
              ),
              title: Text('Gallery',
                  style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
              subtitle: Text('Choose from gallery', style: GoogleFonts.nunito()),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}