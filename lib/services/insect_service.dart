import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../models/insect_model.dart';

class InsectService extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();

  List<InsectModel> _insects = [];
  bool _isLoading = false;
  String _searchQuery = '';

  List<InsectModel> get insects => _filtered;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  List<InsectModel> get _filtered {
    if (_searchQuery.isEmpty) return _insects;
    final q = _searchQuery.toLowerCase();
    return _insects.where((i) {
      return i.name.toLowerCase().contains(q) ||
          i.scientificName.toLowerCase().contains(q) ||
          i.type.toLowerCase().contains(q) ||
          i.category.toLowerCase().contains(q) ||
          i.habitat.toLowerCase().contains(q) ||
          i.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Stream all insects from Firestore
  Stream<List<InsectModel>> streamInsects() {
    return _db
        .collection('insects')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      _insects = snap.docs.map((d) => InsectModel.fromFirestore(d)).toList();
      return _insects;
    });
  }

  // Get single insect
  Future<InsectModel?> getInsect(String id) async {
    try {
      final doc = await _db.collection('insects').doc(id).get();
      if (doc.exists) return InsectModel.fromFirestore(doc);
      return null;
    } catch (e) {
      debugPrint('Error getting insect: $e');
      return null;
    }
  }

  // Add new insect with optional image upload
  Future<String?> addInsect({
    required String name,
    required String scientificName,
    required String type,
    required String category,
    required String description,
    required String habitat,
    required String addedBy,
    File? imageFile,
    String? imageUrl,
    List<String> tags = const [],
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      String finalImageUrl = imageUrl ?? '';

      // Upload image to Firebase Storage if provided
      if (imageFile != null) {
        finalImageUrl = await _uploadImage(imageFile);
      }

      final insect = InsectModel(
        id: _uuid.v4(),
        name: name,
        scientificName: scientificName,
        type: type,
        category: category,
        description: description,
        habitat: habitat,
        imageUrl: finalImageUrl,
        addedBy: addedBy,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        tags: tags,
      );

      final docRef = await _db
          .collection('insects')
          .add(insect.toFirestore());

      _isLoading = false;
      notifyListeners();
      return docRef.id;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Error adding insect: $e');
      rethrow;
    }
  }

  // Update existing insect
  Future<void> updateInsect({
    required String id,
    required Map<String, dynamic> data,
    File? newImageFile,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (newImageFile != null) {
        data['imageUrl'] = await _uploadImage(newImageFile);
      }
      data['updatedAt'] = Timestamp.now();

      await _db.collection('insects').doc(id).update(data);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Delete insect
  Future<void> deleteInsect(String id) async {
    try {
      await _db.collection('insects').doc(id).delete();
      _insects.removeWhere((i) => i.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting insect: $e');
      rethrow;
    }
  }

  // Upload image to Firebase Storage
  Future<String> _uploadImage(File file) async {
    final fileName = '${_uuid.v4()}.jpg';
    final ref = _storage.ref().child('insect_images/$fileName');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  // Get insects by category
  List<InsectModel> getByCategory(String category) {
    return _insects
        .where((i) => i.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  // Get insects by type
  List<InsectModel> getByType(String type) {
    return _insects
        .where((i) => i.type.toLowerCase() == type.toLowerCase())
        .toList();
  }

  // Generate quiz questions from database insects
  List<QuizQuestion> generateQuizFromDatabase() {
    if (_insects.length < 4) return [];

    final List<QuizQuestion> questions = [];
    final shuffled = List<InsectModel>.from(_insects)..shuffle();

    for (int i = 0; i < shuffled.length && i < 10; i++) {
      final correct = shuffled[i];
      final wrongOptions = (shuffled.where((ins) => ins.id != correct.id).toList()..shuffle())
          .take(3)
          .map((ins) => ins.name)
          .toList();

      final options = [...wrongOptions, correct.name]..shuffle();
      final correctIndex = options.indexOf(correct.name);

      questions.add(QuizQuestion(
        question: 'What insect is described as: "${correct.description.substring(0, correct.description.length.clamp(0, 80))}..."?',
        options: options,
        correctIndex: correctIndex,
        explanation: '${correct.name} (${correct.scientificName}) is a ${correct.type} found in ${correct.habitat}.',
        imageUrl: correct.imageUrl.isNotEmpty ? correct.imageUrl : null,
      ));
    }

    return questions;
  }
}