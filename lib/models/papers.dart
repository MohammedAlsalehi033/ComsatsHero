import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class PaperService {
  static final CollectionReference papersCollection = FirebaseFirestore.instance.collection('papers');

  static Future<DocumentReference<Object?>> addPaper(String year, String subject, String type, String userId, String filePath, String downloadURL) async {
    return await papersCollection.add({
      'year': year,
      'subject': subject,
      'uploadDate': Timestamp.now(),
      'userId': userId,
      'filePath': filePath,
      'downloadURL': downloadURL,
      'verified': false,
      'type': type,
    });
  }

  static Stream<QuerySnapshot> getPapers() {
    return papersCollection.snapshots();
  }

  static Stream<QuerySnapshot> getVerifiedPapers() {
    return papersCollection.where('verified', isEqualTo: true).snapshots();
  }

  static Stream<QuerySnapshot> getUnVerifiedPapers() {
    return FirebaseFirestore.instance
        .collection('papers')
        .where('verified', isEqualTo: false)
        .orderBy('uploadDate', descending: true) // Correct usage of orderBy
        .snapshots();
  }

  static Stream<QuerySnapshot> searchPapers({
    required String subject,
    String? year,
    String? type,
  }) {
    Query query = papersCollection.where('subject', isEqualTo: subject)
        .where('verified', isEqualTo: true);

    if (year != null && year.isNotEmpty && year != "any (Will select all options)") {
      query = query.where('year', isEqualTo: year);
    }

    if (type != null && type.isNotEmpty && type != "any (Will select all options)") {
      query = query.where('type', isEqualTo: type);
    }

    return query.snapshots();
  }

  static Future<List<DocumentSnapshot>> fetchSimilarPapers(
      String subject,
      String type,
      String year,
      String currentPaperId
      ) async {
    var querySnapshot = await FirebaseFirestore.instance
        .collection('papers')
        .where('subject', isEqualTo: subject)
        .where('type', isEqualTo: type)
        .where('year', isEqualTo: year)
        .get();

    // Exclude the current paper
    var similarPapers = querySnapshot.docs.where((doc) => doc.id != currentPaperId).toList();
    return similarPapers;
  }

  /// Marks a paper verified and gives the uploader +1, exactly once:
  /// verifying an already-verified paper changes nothing.
  static Future<void> verifyPaper(DocumentSnapshot paper) async {
    final db = FirebaseFirestore.instance;
    final paperRef = papersCollection.doc(paper.id);
    await db.runTransaction((tx) async {
      final fresh = await tx.get(paperRef);
      final data = fresh.data() as Map<String, dynamic>?;
      if (data == null || data['verified'] == true) return;
      final userRef = db.collection('users').doc(data['userId'] as String);
      final userSnap = await tx.get(userRef);
      tx.update(paperRef, {'verified': true});
      if (userSnap.exists) {
        tx.update(userRef, {'rank': FieldValue.increment(1)});
      }
    });
  }

  /// Deletes a paper's record and its uploaded file. Returns whether the
  /// paper had been verified (and so had earned its uploader a point).
  static Future<bool> deletePaper(String id) async {
    final ref = papersCollection.doc(id);
    final snap = await ref.get();
    final data = snap.data() as Map<String, dynamic>?;
    await ref.delete();
    final filePath = data?['filePath'] as String?;
    if (filePath != null && filePath.isNotEmpty) {
      try {
        await FirebaseStorage.instance.ref(filePath).delete();
      } catch (e) {
        debugPrint('Could not delete file $filePath: $e');
      }
    }
    return data?['verified'] == true;
  }

  static Future<void> updatePaper(String paperId, Map<String, dynamic> updatedData) async {
    try {
      await FirebaseFirestore.instance.collection('papers').doc(paperId).update(updatedData);
    } catch (e) {
      debugPrint('Failed to update paper: $e');
      rethrow;
    }
  }

}
