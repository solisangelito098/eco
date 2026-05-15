import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/inaturalist_service.dart';
import '../utils/app_theme.dart';

class ApiFactsScreen extends StatefulWidget {
  const ApiFactsScreen({super.key});

  @override
  State<ApiFactsScreen> createState() => _ApiFactsScreenState();
}

class _ApiFactsScreenState extends State<ApiFactsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchCtrl = TextEditingController();

  List<INatTaxon> _popular = [];
  List<INatTaxon> _searchResults = [];
  List<INatObservation> _phObservations = [];

  bool _loadingPopular = true;
  bool _loadingSearch = false;
  bool _loadingObs = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadPopular();
    _loadPHObservations();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPopular() async {
    final service = context.read<INaturalistService>();
    final results = await service.getPopularInsects();
    if (mounted) setState(() { _popular = results; _loadingPopular = false; });
  }

  Future<void> _loadPHObservations() async {
    final service = context.read<INaturalistService>();
    final results = await service.getPhilippineObservations();
    if (mounted) setState(() { _phObservations = results; _loadingObs = false; });
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() { _searchResults = []; _loadingSearch = false; });
      return;
    }
    setState(() => _loadingSearch = true);
    final service = context.read<INaturalistService>();
    final results = await service.searchInsects(query);
    if (mounted) setState(() { _searchResults = results; _loadingSearch = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.softCream,
      appBar: AppBar(
        title: const Text('Insect Facts'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.accentAmber,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: GoogleFonts.nunito(fontWeight: FontWeight.w700),
          tabs: const [
            Tab(icon: Icon(Icons.star_rounded), text: 'Popular'),
            Tab(icon: Icon(Icons.search), text: 'Search'),
            Tab(icon: Icon(Icons.location_on_outlined), text: 'PH Sightings'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPopularTab(),
          _buildSearchTab(),
          _buildPHTab(),
        ],
      ),
    );
  }

  Widget _buildPopularTab() {
    if (_loadingPopular) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_popular.isEmpty) {
      return _buildError('Could not load data. Check your internet connection.');
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _popular.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) => _TaxonCard(taxon: _popular[i]),
    );
  }

  Widget _buildSearchTab() {
    return Column(
      children: [
        Container(
          color: AppTheme.primaryGreen,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: TextField(
            controller: _searchCtrl,
            onSubmitted: _search,
            style: GoogleFonts.nunito(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search: butterfly, beetle, bee...',
              hintStyle: GoogleFonts.nunito(color: Colors.white60),
              prefixIcon: const Icon(Icons.search, color: Colors.white70),
              suffixIcon: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white70),
                onPressed: () => _search(_searchCtrl.text),
              ),
              filled: true,
              fillColor: Colors.white.withOpacity(0.15),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: _loadingSearch
              ? const Center(child: CircularProgressIndicator())
              : _searchResults.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('🔍', style: TextStyle(fontSize: 52)),
                          const SizedBox(height: 12),
                          Text(
                            'Search insects from iNaturalist',
                            style: GoogleFonts.nunito(
                                fontSize: 16, color: Colors.black54),
                          ),
                          Text(
                            'Type a name and press Enter',
                            style: GoogleFonts.nunito(
                                fontSize: 13, color: Colors.black38),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _searchResults.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, i) =>
                          _TaxonCard(taxon: _searchResults[i]),
                    ),
        ),
      ],
    );
  }

  Widget _buildPHTab() {
    if (_loadingObs) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_phObservations.isEmpty) {
      return _buildError('No Philippine observations found.');
    }
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: Colors.white,
          child: Row(
            children: [
              const Text('🇵🇭', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                'Recent insect sightings in the Philippines',
                style: GoogleFonts.nunito(
                    fontSize: 13,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _phObservations.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) =>
                _ObservationCard(observation: _phObservations[i]),
          ),
        ),
      ],
    );
  }

  Widget _buildError(String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('😔', style: TextStyle(fontSize: 52)),
            const SizedBox(height: 12),
            Text(msg,
                style: GoogleFonts.nunito(color: Colors.black54),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                _loadPopular();
                _loadPHObservations();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaxonCard extends StatelessWidget {
  final INatTaxon taxon;
  const _TaxonCard({required this.taxon});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          if (taxon.imageUrl != null)
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(
                taxon.imageUrl!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 100,
                  color: AppTheme.primaryGreen.withOpacity(0.1),
                  child: const Center(
                      child: Text('🐛', style: TextStyle(fontSize: 48))),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name
                Text(
                  taxon.displayName,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkBrown,
                  ),
                ),
                if (taxon.commonName != null && taxon.commonName != taxon.name)
                  Text(
                    taxon.name,
                    style: GoogleFonts.nunito(
                      fontStyle: FontStyle.italic,
                      color: Colors.black45,
                      fontSize: 13,
                    ),
                  ),
                const SizedBox(height: 8),

                // Observations count
                Row(
                  children: [
                    Icon(Icons.remove_red_eye_outlined,
                        size: 14, color: Colors.black45),
                    const SizedBox(width: 4),
                    Text(
                      '${taxon.observationsCount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} observations',
                      style: GoogleFonts.nunito(
                          fontSize: 12, color: Colors.black45),
                    ),
                  ],
                ),

                // Conservation status
                if (taxon.conservationStatus != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Text(
                      '⚠️ ${taxon.conservationStatus}',
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],

                // Summary
                if (taxon.wikipediaSummary != null &&
                    taxon.wikipediaSummary!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    taxon.wikipediaSummary!.length > 250
                        ? '${taxon.wikipediaSummary!.substring(0, 250)}...'
                        : taxon.wikipediaSummary!,
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),
                ],

                // iNaturalist attribution
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.public, size: 12, color: Colors.black26),
                    const SizedBox(width: 4),
                    Text(
                      'Source: iNaturalist',
                      style: GoogleFonts.nunito(
                          fontSize: 11, color: Colors.black38),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ObservationCard extends StatelessWidget {
  final INatObservation observation;
  const _ObservationCard({required this.observation});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: observation.imageUrl != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  observation.imageUrl!,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 60,
                    height: 60,
                    color: AppTheme.primaryGreen.withOpacity(0.1),
                    child: const Center(
                        child: Text('🐛', style: TextStyle(fontSize: 28))),
                  ),
                ),
              )
            : Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                    child: Text('🐛', style: TextStyle(fontSize: 28))),
              ),
        title: Text(
          observation.commonName ?? observation.taxonName ?? 'Unknown Insect',
          style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (observation.taxonName != null)
              Text(
                observation.taxonName!,
                style: GoogleFonts.nunito(
                    fontStyle: FontStyle.italic,
                    color: Colors.black45,
                    fontSize: 12),
              ),
            if (observation.placeName != null)
              Row(
                children: [
                  const Icon(Icons.place_outlined,
                      size: 12, color: Colors.black38),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Text(
                      observation.placeName!,
                      style: GoogleFonts.nunito(
                          fontSize: 12, color: Colors.black45),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            if (observation.observedOn != null)
              Text(
                '${observation.observedOn!.day}/${observation.observedOn!.month}/${observation.observedOn!.year}',
                style: GoogleFonts.nunito(
                    fontSize: 11, color: Colors.black38),
              ),
          ],
        ),
        trailing: observation.quality == 'research'
            ? Tooltip(
                message: 'Research Quality',
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Text(
                    '✔ RG',
                    style: GoogleFonts.nunito(
                        color: Colors.green.shade700,
                        fontSize: 11,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
