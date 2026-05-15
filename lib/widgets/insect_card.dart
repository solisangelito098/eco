import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/insect_model.dart';
import '../utils/app_theme.dart';

class InsectCard extends StatelessWidget {
  final InsectModel insect;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const InsectCard({
    super.key,
    required this.insect,
    required this.onTap,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final catColor = insect.category == 'Beneficial'
        ? Colors.green
        : insect.category == 'Harmful'
            ? Colors.red
            : Colors.grey;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.08),
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(16),
              ),
              child: insect.imageUrl.isNotEmpty
                  ? Image.network(
                      insect.imageUrl,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),

            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            insect.name,
                            style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: AppTheme.darkBrown,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: catColor.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: catColor.shade200),
                          ),
                          child: Text(
                            insect.category,
                            style: GoogleFonts.nunito(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: catColor.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (insect.scientificName.isNotEmpty)
                      Text(
                        insect.scientificName,
                        style: GoogleFonts.nunito(
                          fontStyle: FontStyle.italic,
                          fontSize: 12,
                          color: Colors.black45,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      insect.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: Colors.black54,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            insect.type,
                            style: GoogleFonts.nunito(
                              fontSize: 10,
                              color: AppTheme.primaryGreen,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: onEdit,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(Icons.edit_outlined,
                                size: 18, color: Colors.blueGrey.shade400),
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: onDelete,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(Icons.delete_outline,
                                size: 18, color: Colors.red.shade300),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    final emojis = {
      'beetle': '🪲',
      'butterfly': '🦋',
      'bee': '🐝',
      'ant': '🐜',
      'moth': '🦗',
      'grasshopper': '🦗',
      'dragonfly': '🪰',
      'fly': '🪰',
    };
    return Container(
      width: 100,
      height: 100,
      color: AppTheme.primaryGreen.withOpacity(0.1),
      child: Center(
        child: Text(
          emojis[insect.type.toLowerCase()] ?? '🐛',
          style: const TextStyle(fontSize: 40),
        ),
      ),
    );
  }
}
