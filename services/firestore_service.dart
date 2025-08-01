import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  static final _firestore = FirebaseFirestore.instance;

  static Future<void> saveDailyScene(Map<String, String> scene) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final today = DateTime.now();
    final docId = '${today.year}-${today.month}-${today.day}';
    await _firestore.collection('users').doc(uid).collection('daily_scenes').doc(docId).set(scene);
  }

  static Future<Map<String, dynamic>?> getTodayScene() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    final today = DateTime.now();
    final docId = '${today.year}-${today.month}-${today.day}';
    final doc = await _firestore.collection('users').doc(uid).collection('daily_scenes').doc(docId).get();
    return doc.exists ? doc.data() : null;
  }

  static Future<void> addMemory(String url, String type) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final now = DateTime.now();
    final docId = '${now.year}-${now.month}-${now.day}';
    await _firestore.collection('users').doc(uid).collection('memories').add({
      'url': url,
      'type': type,
      'date': now,
      'day_id': docId,
    });
  }
} 