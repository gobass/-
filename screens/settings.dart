import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _scenarioType;
  List<String> _docLevels = [];
  String? _music;
  bool _loading = false;
  final _types = ['دراما', 'أكشن', 'حب', 'كوميدي', 'هادئ'];
  final _levels = ['صور', 'صوت', 'فيديو'];
  final _musics = ['موسيقى 1', 'موسيقى 2', 'موسيقى 3'];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _loading = true);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = doc.data() ?? {};
    setState(() {
      _scenarioType = data['scenarioType'] ?? _types.first;
      _docLevels = List<String>.from(data['docLevels'] ?? _levels);
      _music = data['music'] ?? _musics.first;
      _loading = false;
    });
  }

  Future<void> _saveSettings() async {
    setState(() => _loading = true);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'scenarioType': _scenarioType,
      'docLevels': _docLevels,
      'music': _music,
    }, SetOptions(merge: true));
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الإعدادات!')));
  }

  Future<void> _deleteAccount() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    setState(() => _loading = true);
    await FirebaseFirestore.instance.collection('users').doc(uid).delete();
    await AuthService.signOut();
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: ListView(
                children: [
                  const Text('نوع السيناريوهات:', style: TextStyle(fontWeight: FontWeight.bold)),
                  DropdownButton<String>(
                    value: _scenarioType,
                    items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (v) => setState(() => _scenarioType = v),
                  ),
                  const SizedBox(height: 24),
                  const Text('مستوى التوثيق:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Wrap(
                    spacing: 8,
                    children: _levels.map((l) => FilterChip(
                      label: Text(l),
                      selected: _docLevels.contains(l),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _docLevels.add(l);
                          } else {
                            _docLevels.remove(l);
                          }
                        });
                      },
                    )).toList(),
                  ),
                  const SizedBox(height: 24),
                  const Text('الموسيقى التلقائية:', style: TextStyle(fontWeight: FontWeight.bold)),
                  DropdownButton<String>(
                    value: _music,
                    items: _musics.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                    onChanged: (v) => setState(() => _music = v),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _saveSettings,
                    child: const Text('حفظ الإعدادات'),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: _deleteAccount,
                    child: const Text('حذف الحساب أو تصفير البيانات'),
                  ),
                ],
              ),
            ),
    );
  }
} 