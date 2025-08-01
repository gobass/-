import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  int _scenes = 0;
  int _memories = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final scenesSnap = await FirebaseFirestore.instance
        .collection('users').doc(uid).collection('daily_scenes').get();
    final memoriesSnap = await FirebaseFirestore.instance
        .collection('users').doc(uid).collection('memories').get();
    setState(() {
      _scenes = scenesSnap.size;
      _memories = memoriesSnap.size;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إنجازاتي')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('عدد المشاهد المنفذة: $_scenes', style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 24),
                  Text('عدد الذكريات المحفوظة: $_memories', style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 32),
                  if (_scenes > 10)
                    const Text('🏆 مخرج نشيط!', style: TextStyle(fontSize: 24, color: Colors.amber)),
                  if (_memories > 20)
                    const Text('🎬 صانع ذكريات محترف!', style: TextStyle(fontSize: 24, color: Colors.green)),
                ],
              ),
            ),
    );
  }
} 