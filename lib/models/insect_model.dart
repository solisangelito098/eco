import 'package:cloud_firestore/cloud_firestore.dart';

class InsectModel {
  final String id;
  final String name;
  final String scientificName;
  final String type; // e.g. Beetle, Butterfly, Bee, Pest, Beneficial
  final String category; // Harmful, Beneficial, Neutral
  final String description;
  final String habitat;
  final String imageUrl;
  final String addedBy; // user uid
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> tags;

  InsectModel({
    required this.id,
    required this.name,
    required this.scientificName,
    required this.type,
    required this.category,
    required this.description,
    required this.habitat,
    required this.imageUrl,
    required this.addedBy,
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
  });

  factory InsectModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return InsectModel(
      id: doc.id,
      name: data['name'] ?? '',
      scientificName: data['scientificName'] ?? '',
      type: data['type'] ?? '',
      category: data['category'] ?? 'Neutral',
      description: data['description'] ?? '',
      habitat: data['habitat'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      addedBy: data['addedBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      tags: List<String>.from(data['tags'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'scientificName': scientificName,
      'type': type,
      'category': category,
      'description': description,
      'habitat': habitat,
      'imageUrl': imageUrl,
      'addedBy': addedBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'tags': tags,
    };
  }

  InsectModel copyWith({
    String? name,
    String? scientificName,
    String? type,
    String? category,
    String? description,
    String? habitat,
    String? imageUrl,
    List<String>? tags,
  }) {
    return InsectModel(
      id: id,
      name: name ?? this.name,
      scientificName: scientificName ?? this.scientificName,
      type: type ?? this.type,
      category: category ?? this.category,
      description: description ?? this.description,
      habitat: habitat ?? this.habitat,
      imageUrl: imageUrl ?? this.imageUrl,
      addedBy: addedBy,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      tags: tags ?? this.tags,
    );
  }
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? imageUrl;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.imageUrl,
  });
}