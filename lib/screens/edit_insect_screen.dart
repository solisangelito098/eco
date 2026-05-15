import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../services/insect_service.dart';
import '../models/insect_model.dart';
import '../utils/app_theme.dart';
import '../widgets/eco_text_field.dart';
import '../widgets/eco_button.dart';

class EditInsectScreen extends StatefulWidget {
  final String insectId;
  const EditInsectScreen({super.key, required this.insectId});

  @override
  State<EditInsectScreen> createState() => _EditInsectScreenState();
}

class _EditInsectScreenState extends State<EditInsectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _sciNameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _habitatCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();

  String _selectedType = 'Beetle';
  String _selectedCategory = 'Neutral';
  File? _newImageFile;
  InsectModel? _insect;
  bool _loading = false;
  bool _fetchingInsect = true;

  final _types = [
    'Beetle', 'Butterfly', 'Bee', 'Ant', 'Dragonfly',
    'Moth', 'Grasshopper', 'Fly', 'Spider', 'Other'
  ];
  final _categories = ['Beneficial', 'Harmful', 'Neutral'];

  @override
  void initState() {
    super.initState();
    _loadInsect();
  }

  Future<void> _loadInsect() async {
    final insect =
        await context.read<InsectService>().getInsect(widget.insectId);
    if (insect != null && mounted) {
      setState(() {
        _insect = insect;
        _nameCtrl.text = insect.name;
        _sciNameCtrl.text = insect.scientificName;
        _descCtrl.text = insect.description;
        _habitatCtrl.text = insect.habitat;
        _tagsCtrl.text = insect.tags.join(', ');
        _selectedType = _types.contains(insect.type) ? insect.type : 'Other';
        _selectedCategory = _categories.contains(insect.category)
            ? insect.category
            : 'Neutral';
        _fetchingInsect = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _newImageFile = File(picked.path));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final tags = _tagsCtrl.text.isNotEmpty
          ? _tagsCtrl.text.split(',').map((t) => t.trim()).toList()
          : <String>[];

      await context.read<InsectService>().updateInsect(
        id: widget.insectId,
        data: {
          'name': _nameCtrl.text.trim(),
          'scientificName': _sciNameCtrl.text.trim(),
          'type': _selectedType,
          'category': _selectedCategory,
          'description': _descCtrl.text.trim(),
          'habitat': _habitatCtrl.text.trim(),
          'tags': tags,
        },
        newImageFile: _newImageFile,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Insect updated successfully!'),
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
    if (_fetchingInsect) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppTheme.softCream,
      appBar: AppBar(
        title: const Text('Edit Insect'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Image preview + change
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: AppTheme.primaryGreen.withOpacity(0.3), width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _newImageFile != null
                          ? Image.file(_newImageFile!, fit: BoxFit.cover)
                          : (_insect?.imageUrl.isNotEmpty == true
                              ? Image.network(_insect!.imageUrl,
                                  fit: BoxFit.cover)
                              : Container(
                                  color: AppTheme.primaryGreen.withOpacity(0.1),
                                  child: const Center(
                                      child: Text('🐛',
                                          style:
                                              TextStyle(fontSize: 64))))),
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.camera_alt,
                                  color: Colors.white, size: 16),
                              const SizedBox(width: 6),
                              Text('Change Photo',
                                  style: GoogleFonts.nunito(
                                      color: Colors.white, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            EcoTextField(
              controller: _nameCtrl,
              label: 'Common Name *',
              prefixIcon: Icons.bug_report_outlined,
              validator: (v) => v!.isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 14),
            EcoTextField(
              controller: _sciNameCtrl,
              label: 'Scientific Name',
              prefixIcon: Icons.science_outlined,
            ),
            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              value: _selectedType,
              onChanged: (v) => setState(() => _selectedType = v!),
              decoration: InputDecoration(
                labelText: 'Insect Type',
                prefixIcon: const Icon(Icons.category_outlined,
                    color: AppTheme.primaryGreen),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
              items: _types
                  .map((t) => DropdownMenuItem(
                      value: t, child: Text(t, style: GoogleFonts.nunito())))
                  .toList(),
            ),
            const SizedBox(height: 14),

            // Category
            Text('Category',
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.darkBrown)),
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
                      child: Container(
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
                            Text(cat,
                                style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected ? color : Colors.black54)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            EcoTextField(
              controller: _habitatCtrl,
              label: 'Habitat',
              prefixIcon: Icons.forest_outlined,
            ),
            const SizedBox(height: 14),
            EcoTextField(
              controller: _descCtrl,
              label: 'Description *',
              prefixIcon: Icons.description_outlined,
              maxLines: 5,
              validator: (v) => v!.isEmpty ? 'Description is required' : null,
            ),
            const SizedBox(height: 14),
            EcoTextField(
              controller: _tagsCtrl,
              label: 'Tags (comma-separated)',
              prefixIcon: Icons.label_outline,
            ),
            const SizedBox(height: 28),

            EcoButton(
              label: 'Save Changes',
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
}