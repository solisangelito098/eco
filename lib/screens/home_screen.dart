import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/insect_service.dart';
import '../utils/app_theme.dart';
import '../widgets/home_feature_card.dart';
import '../widgets/insect_stat_chip.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final insectService = context.watch<InsectService>();
    final name = auth.currentUser?.displayName ?? 'Explorer';

    return Scaffold(
      backgroundColor: AppTheme.softCream,
      body: CustomScrollView(
        slivers: [
          // Hero AppBar
          SliverAppBar(
            expandedHeight: 220,
            floating: false,
            pinned: true,
            backgroundColor: AppTheme.primaryGreen,
            actions: [
              IconButton(
                icon: const Icon(Icons.person_outline, color: Colors.white),
                onPressed: () => context.push('/profile'),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text('🪲',
                                  style: TextStyle(fontSize: 28)),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'EcoBug Cloud',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Hello, $name! 👋',
                          style: GoogleFonts.nunito(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'What insect will you discover today?',
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats row
                  StreamBuilder(
                    stream: insectService.streamInsects(),
                    builder: (context, snapshot) {
                      final insects = snapshot.data ?? [];
                      final beneficial =
                          insects.where((i) => i.category == 'Beneficial').length;
                      final harmful =
                          insects.where((i) => i.category == 'Harmful').length;

                      return Row(
                        children: [
                          InsectStatChip(
                            label: 'Total',
                            value: insects.length.toString(),
                            color: AppTheme.primaryGreen,
                            icon: '🐛',
                          ),
                          const SizedBox(width: 10),
                          InsectStatChip(
                            label: 'Beneficial',
                            value: beneficial.toString(),
                            color: AppTheme.leafGreen,
                            icon: '🐝',
                          ),
                          const SizedBox(width: 10),
                          InsectStatChip(
                            label: 'Harmful',
                            value: harmful.toString(),
                            color: AppTheme.dangerRed,
                            icon: '🦟',
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 28),

                  Text(
                    'Explore',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkBrown,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Feature cards grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.05,
                    children: [
                      HomeFeatureCard(
                        emoji: '📋',
                        title: 'Insect Database',
                        subtitle: 'Browse & search all insects',
                        color: AppTheme.primaryGreen,
                        onTap: () => context.push('/insects'),
                      ),
                      HomeFeatureCard(
                        emoji: '➕',
                        title: 'Add Insect',
                        subtitle: 'Contribute a new entry',
                        color: AppTheme.leafGreen,
                        onTap: () => context.push('/add'),
                      ),
                      HomeFeatureCard(
                        emoji: '🧠',
                        title: 'Quiz Mode',
                        subtitle: 'Test your insect knowledge',
                        color: AppTheme.accentAmber,
                        onTap: () => context.push('/quiz'),
                      ),
                      HomeFeatureCard(
                        emoji: '🔬',
                        title: 'Insect Facts',
                        subtitle: 'Discover facts via iNaturalist',
                        color: AppTheme.skyBlue,
                        onTap: () => context.push('/facts'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Recent insects
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recently Added',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkBrown,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push('/insects'),
                        child: Text(
                          'See all',
                          style: GoogleFonts.nunito(
                            color: AppTheme.primaryGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  StreamBuilder(
                    stream: insectService.streamInsects(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final insects = snapshot.data ?? [];
                      if (insects.isEmpty) {
                        return _buildEmptyState(context);
                      }
                      final recent = insects.take(5).toList();
                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: recent.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final insect = recent[index];
                          return InkWell(
                            onTap: () => context.push('/insects/${insect.id}'),
                            borderRadius: BorderRadius.circular(16),
                            child: Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                leading: insect.imageUrl.isNotEmpty
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.network(
                                          insect.imageUrl,
                                          width: 52,
                                          height: 52,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              _bugIcon(insect.type),
                                        ),
                                      )
                                    : _bugIcon(insect.type),
                                title: Text(
                                  insect.name,
                                  style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w700),
                                ),
                                subtitle: Text(
                                  insect.scientificName.isNotEmpty
                                      ? insect.scientificName
                                      : insect.type,
                                  style: GoogleFonts.nunito(
                                      fontSize: 12,
                                      color: Colors.black54,
                                      fontStyle: FontStyle.italic),
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: insect.category == 'Beneficial'
                                        ? Colors.green.shade50
                                        : insect.category == 'Harmful'
                                            ? Colors.red.shade50
                                            : Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: insect.category == 'Beneficial'
                                          ? Colors.green.shade200
                                          : insect.category == 'Harmful'
                                              ? Colors.red.shade200
                                              : Colors.grey.shade300,
                                    ),
                                  ),
                                  child: Text(
                                    insect.category,
                                    style: GoogleFonts.nunito(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: insect.category == 'Beneficial'
                                          ? Colors.green.shade700
                                          : insect.category == 'Harmful'
                                              ? Colors.red.shade700
                                              : Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add'),
        backgroundColor: AppTheme.primaryGreen,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Add Insect',
            style: GoogleFonts.nunito(
                color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _bugIcon(String type) {
    final emojis = {
      'beetle': '🪲',
      'butterfly': '🦋',
      'bee': '🐝',
      'ant': '🐜',
      'dragonfly': '🪰',
      'moth': '🦗',
      'grasshopper': '🦗',
      'fly': '🪰',
    };
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(
          emojis[type.toLowerCase()] ?? '🐛',
          style: const TextStyle(fontSize: 28),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text('🌱', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            'No insects yet!',
            style: GoogleFonts.playfairDisplay(
                fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Be the first to add an insect to the database.',
            style: GoogleFonts.nunito(color: Colors.black54),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => context.push('/add'),
            icon: const Icon(Icons.add),
            label: const Text('Add First Insect'),
          ),
        ],
      ),
    );
  }
}