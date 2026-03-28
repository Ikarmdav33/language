import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:language/models/language_models.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream of categories from Firestore
  Stream<List<LanguageCategory>> streamCategories() {
    return _db.collection('categories').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return LanguageCategory.fromJson(data);
      }).toList();
    });
  }

  // Save user progress
  Future<void> saveProgress(String userId, String lessonId, bool completed) async {
    await _db.collection('users').doc(userId).collection('progress').doc(lessonId).set({
      'completed': completed,
      'last_accessed': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
