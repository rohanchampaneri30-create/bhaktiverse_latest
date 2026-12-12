import 'package:cloud_firestore/cloud_firestore.dart';

class ContentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> gitaChapters() =>
      _db.collection('gita_chapters').orderBy('chapterNo').snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> gitaVerses(String chapterId) =>
      _db.collection('gita_verses').where('chapterId', isEqualTo: chapterId).orderBy('verseNo').snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> bhajans() =>
      _db.collection('bhajans').where('isActive', isEqualTo: true).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> meditation() =>
      _db.collection('meditation').where('isActive', isEqualTo: true).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> quizzes() =>
      _db.collection('quizzes').where('isActive', isEqualTo: true).snapshots();
}
