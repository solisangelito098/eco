import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

/// iNaturalist API - Free, no API key required
/// Docs: https://api.inaturalist.org/v1/docs/
class INaturalistService {
  static const String _baseUrl = 'https://api.inaturalist.org/v1';

  // Insecta taxon ID in iNaturalist
  static const int _insectaTaxonId = 47158;

  /// Search for insects by name
  Future<List<INatTaxon>> searchInsects(String query) async {
    try {
      final uri = Uri.parse('$_baseUrl/taxa').replace(queryParameters: {
        'q': query,
        'taxon_id': '$_insectaTaxonId',
        'rank': 'species',
        'per_page': '20',
        'locale': 'en',
      });

      final response = await http.get(uri).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final results = data['results'] as List;
        return results.map((r) => INatTaxon.fromJson(r)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('iNaturalist search error: $e');
      return [];
    }
  }

  /// Get popular/featured insects (observations)
  Future<List<INatTaxon>> getPopularInsects() async {
    try {
      final uri = Uri.parse('$_baseUrl/taxa').replace(queryParameters: {
        'taxon_id': '$_insectaTaxonId',
        'rank': 'species',
        'per_page': '20',
        'order': 'desc',
        'order_by': 'observations_count',
        'locale': 'en',
      });

      final response = await http.get(uri).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final results = data['results'] as List;
        return results.map((r) => INatTaxon.fromJson(r)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('iNaturalist popular error: $e');
      return [];
    }
  }

  /// Get detailed taxon info by ID
  Future<INatTaxon?> getTaxonById(int id) async {
    try {
      final uri = Uri.parse('$_baseUrl/taxa/$id');
      final response = await http.get(uri).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final results = data['results'] as List;
        if (results.isNotEmpty) {
          return INatTaxon.fromJson(results.first);
        }
      }
      return null;
    } catch (e) {
      debugPrint('iNaturalist taxon error: $e');
      return null;
    }
  }

  /// Get recent insect observations in the Philippines
  Future<List<INatObservation>> getPhilippineObservations() async {
    try {
      final uri =
          Uri.parse('$_baseUrl/observations').replace(queryParameters: {
        'taxon_id': '$_insectaTaxonId',
        'place_id': '6894', // Philippines place ID in iNaturalist
        'per_page': '20',
        'order': 'desc',
        'order_by': 'created_at',
        'photos': 'true',
        'quality_grade': 'research',
      });

      final response = await http.get(uri).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final results = data['results'] as List;
        return results.map((r) => INatObservation.fromJson(r)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('iNaturalist observations error: $e');
      return [];
    }
  }

  /// Get quiz questions from iNaturalist taxa
  Future<List<Map<String, dynamic>>> fetchQuizTaxa() async {
    try {
      final uri = Uri.parse('$_baseUrl/taxa').replace(queryParameters: {
        'taxon_id': '$_insectaTaxonId',
        'rank': 'species',
        'per_page': '40',
        'order': 'desc',
        'order_by': 'observations_count',
        'photos': 'true',
        'locale': 'en',
      });

      final response = await http.get(uri).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['results']);
      }
      return [];
    } catch (e) {
      debugPrint('iNaturalist quiz error: $e');
      return [];
    }
  }
}

/// Represents a taxon (species) from iNaturalist
class INatTaxon {
  final int id;
  final String name;
  final String? commonName;
  final String? imageUrl;
  final String? wikipediaSummary;
  final int observationsCount;
  final List<String> ancestorNames;
  final String? conservationStatus;

  INatTaxon({
    required this.id,
    required this.name,
    this.commonName,
    this.imageUrl,
    this.wikipediaSummary,
    required this.observationsCount,
    this.ancestorNames = const [],
    this.conservationStatus,
  });

  factory INatTaxon.fromJson(Map<String, dynamic> json) {
    String? imgUrl;
    if (json['default_photo'] != null) {
      imgUrl = json['default_photo']['medium_url'] ??
          json['default_photo']['url'];
    }

    List<String> ancestors = [];
    if (json['ancestors'] != null) {
      ancestors = (json['ancestors'] as List)
          .map((a) => a['name']?.toString() ?? '')
          .where((n) => n.isNotEmpty)
          .toList();
    }

    return INatTaxon(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      commonName: json['preferred_common_name'],
      imageUrl: imgUrl,
      wikipediaSummary: json['wikipedia_summary'],
      observationsCount: json['observations_count'] ?? 0,
      ancestorNames: ancestors,
      conservationStatus: json['conservation_status']?['status_name'],
    );
  }

  String get displayName => commonName ?? name;
}

/// Represents an observation from iNaturalist
class INatObservation {
  final int id;
  final String? taxonName;
  final String? commonName;
  final String? imageUrl;
  final String? placeName;
  final DateTime? observedOn;
  final String? quality;

  INatObservation({
    required this.id,
    this.taxonName,
    this.commonName,
    this.imageUrl,
    this.placeName,
    this.observedOn,
    this.quality,
  });

  factory INatObservation.fromJson(Map<String, dynamic> json) {
    String? imgUrl;
    if (json['photos'] != null && (json['photos'] as List).isNotEmpty) {
      imgUrl = json['photos'][0]['url']?.toString().replaceAll(
            'square',
            'medium',
          );
    }

    DateTime? observed;
    if (json['observed_on'] != null) {
      observed = DateTime.tryParse(json['observed_on']);
    }

    return INatObservation(
      id: json['id'] ?? 0,
      taxonName: json['taxon']?['name'],
      commonName: json['taxon']?['preferred_common_name'],
      imageUrl: imgUrl,
      placeName: json['place_guess'],
      observedOn: observed,
      quality: json['quality_grade'],
    );
  }
}