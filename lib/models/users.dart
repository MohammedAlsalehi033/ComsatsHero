import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  static final CollectionReference usersCollection = FirebaseFirestore.instance.collection('users');

  static Future<void> createUser(String uid, String displayName, String email, String registrationNumber) async {
    return await usersCollection.doc(uid).set({
      'displayName': displayName,
      'email': email,
      'rank': 0,
      'blocked':false
    });
  }

  static Future<DocumentSnapshot> getUser(String uid) async {
    return await usersCollection.doc(uid).get();
  }

  static Future<void> updateUserRank(String uid, int rank) async {
    return await usersCollection.doc(uid).update({'rank': rank});
  }

  static Future<void> addRollNumber (String uid, String rollNumber) async {
    return await usersCollection.doc(uid).update({'rollNumber': rollNumber});
  }


  static Future<void> blockUser(String userId) async {
    await usersCollection.doc(userId).update({'blocked': true, 'rank': 0});
  }

  static Future<bool> isUserBlocked(String uid) async {
    DocumentSnapshot userDoc = await usersCollection.doc(uid).get();
    if (userDoc.exists) {
      final data = userDoc.data() as Map<String, dynamic>?;
      return data?['blocked'] == true;
    } else {
      return false;
    }
  }

  static Stream<QuerySnapshot<Object?>> getChampions() {
    return usersCollection.orderBy('rank', descending: true).limit(10).snapshots();
  }


  /// Takes one point away, never going below zero.
  static Future<void> decreaseRank(String userID) async {
    final ref = usersCollection.doc(userID);
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return;
      final data = snap.data() as Map<String, dynamic>;
      final current = (data['rank'] as num?)?.toInt() ?? 0;
      tx.update(ref, {'rank': current > 0 ? current - 1 : 0});
    });
  }
}
