import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/insect_service.dart';
import '../services/auth_service.dart';
import '../models/insect_model.dart';
import '../utils/app_theme.dart';

class InsectDetailScreen extends StatelessWidget {
  final String insectId;
  const InsectDetailScreen({super.key, required this.insectId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<InsectModel?>(
      future: context.read<InsectService>().getInsect(insectId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        final insect = snapshot.data;
        if (insect == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Not Found')),
            body: const Center(child: Text('Insect not found.')),
          );
        }
        return _InsectDetailView(insect: insect);
      },
    );
  }
}

class _InsectDetailView extends StatelessWidget {
  final InsectModel insect;
  const _InsectDetailView({required this.insect});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    final isOwner = auth.currentUser?.uid == insect.addedBy;
    final catColor = insect.category == 'Beneficial'
        ? Colors.green
        : insect.category == 'Harmful'
            ? Colors.red
            : Colors.grey;

    return Scaffold(
      backgroundColor: AppTheme.softCream,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppTheme.primaryGreen,
            foregroundColor: Colors.white,
            actions: [
              if (isOwner) ...[
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => context.push('/edit/${insect.id}'),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(context),
                ),
              ],
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: insect.imageUrl.isNotEmpty
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          insect.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _buildImagePlaceholder(),
                        ),
                        // Gradient overlay
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.5),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : _buildImagePlaceholder(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + Category badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              insect.name,
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.darkBrown,
                              ),
                            ),
                            if (insect.scientificName.isNotEmpty)
                              Text(
                                insect.scientificName,
                                style: GoogleFonts.nunito(
                                  fontSize: 15,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.black54,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: catColor.shade50,
                          borderRadius: BorderRadius.circular(20),
                          border:
                              Border.all(color: catColor.shade200),
                        ),
                        child: Text(
                          insect.category,
                          style: GoogleFonts.nunito(
                            color: catColor.shade700,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Type chip
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _infoChip(Icons.bug_report_outlined, insect.type,
                          AppTheme.primaryGreen),
                      if (insect.habitat.isNotEmpty)
                        _infoChip(Icons.forest_outlined, insect.habitat,
                            AppTheme.leafGreen),
                      ...insect.tags.map((t) =>
                          _infoChip(Icons.label_outline, t, Colors.blueGrey)),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Description
                  _sectionTitle('Description'),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      insect.description.isNotEmpty
                          ? insect.description
                          : 'No description provided.',
                      style: GoogleFonts.nunito(
                        fontSize: 15,
                        height: 1.6,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Info table
                  _sectionTitle('Details'),
                  const SizedBox(height: 8),
                  _buildInfoTable(context),
                  const SizedBox(height: 32),

                  // Action buttons
                  if (isOwner)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                context.push('/edit/${insect.id}'),
                            icon: const Icon(Icons.edit_outlined),
                            label: Text('Edit',
                                style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w700)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.primaryGreen,
                              side: const BorderSide(
                                  color: AppTheme.primaryGreen),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _confirmDelete(context),
                            icon: const Icon(Icons.delete_outline),
                            label: Text('Delete',
                                style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w700)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: AppTheme.primaryGreen.withOpacity(0.3),
      child: const Center(
        child: Text('🐛', style: TextStyle(fontSize: 80)),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.playfairDisplay(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppTheme.darkBrown,
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.nunito(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTable(BuildContext context) {
    final rows = [
      ['Type', insect.type],
      ['Category', insect.category],
      ['Habitat', insect.habitat.isNotEmpty ? insect.habitat : '—'],
      [
        'Added',
        '${insect.createdAt.day}/${insect.createdAt.month}/${insect.createdAt.year}'
      ],
      [
        'Updated',
        '${insect.updatedAt.day}/${insect.updatedAt.month}/${insect.updatedAt.year}'
      ],
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: rows.asMap().entries.map((entry) {
          final i = entry.key;
          final row = entry.value;
          return Container(
            decoration: BoxDecoration(
              border: i < rows.length - 1
                  ? const Border(
                      bottom: BorderSide(color: Color(0xFFEEEEEE)))
                  : null,
            ),
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 90,
                  child: Text(
                    row[0],
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      color: Colors.black45,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    row[1],
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Insect',
            style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        content: Text(
          'Are you sure you want to delete "${insect.name}"? This cannot be undone.',
          style: GoogleFonts.nunito(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.nunito()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<InsectService>().deleteInsect(insect.id);
              if (context.mounted) context.pop();
            },
            child: Text('Delete',
                style: GoogleFonts.nunito(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}