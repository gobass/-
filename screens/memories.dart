import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:video_player/video_player.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:share_plus/share_plus.dart';

class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key});

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  String? _selectedMonth;
  List<Map<String, dynamic>> _memories = [];
  bool _loading = true;
  final months = List.generate(12, (i) => i + 1);

  @override
  void initState() {
    super.initState();
    _fetchMemories();
  }

  Future<void> _fetchMemories() async {
    setState(() => _loading = true);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('memories')
        .orderBy('date', descending: true)
        .get();
    _memories = snap.docs.map((d) => d.data()).toList();
    setState(() => _loading = false);
  }

  List<Map<String, dynamic>> get _filteredMemories {
    if (_selectedMonth == null) return _memories;
    return _memories.where((m) {
      final date = (m['date'] as Timestamp).toDate();
      return date.month.toString() == _selectedMonth;
    }).toList();
  }

  Widget _buildMemoryTile(Map<String, dynamic> memory) {
    final type = memory['type'];
    final url = memory['url'];
    if (type == 'image') {
      return GestureDetector(
        onTap: () => Share.share(url),
        child: Image.network(url, fit: BoxFit.cover),
      );
    } else if (type == 'video') {
      return _VideoTile(url: url);
    } else if (type == 'audio') {
      return _AudioTile(url: url);
    }
    return const SizedBox();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ذكرياتي')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: DropdownButton<String>(
                    hint: const Text('اختر الشهر'),
                    value: _selectedMonth,
                    items: months
                        .map((m) => DropdownMenuItem(
                              value: m.toString(),
                              child: Text('شهر $m'),
                            ))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedMonth = val),
                  ),
                ),
                Expanded(
                  child: _filteredMemories.isEmpty
                      ? const Center(child: Text('لا يوجد ذكريات لهذا الشهر'))
                      : GridView.builder(
                          padding: const EdgeInsets.all(8),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                          itemCount: _filteredMemories.length,
                          itemBuilder: (ctx, i) => _buildMemoryTile(_filteredMemories[i]),
                        ),
                ),
              ],
            ),
    );
  }
}

class _VideoTile extends StatefulWidget {
  final String url;
  const _VideoTile({required this.url});
  @override
  State<_VideoTile> createState() => _VideoTileState();
}

class _VideoTileState extends State<_VideoTile> {
  late VideoPlayerController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.network(widget.url)
      ..initialize().then((_) {
        setState(() => _initialized = true);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Share.share(widget.url),
      child: _initialized
          ? AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  VideoPlayer(_controller),
                  const Align(
                    alignment: Alignment.center,
                    child: Icon(Icons.play_circle, color: Colors.white, size: 48),
                  ),
                ],
              ),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}

class _AudioTile extends StatefulWidget {
  final String url;
  const _AudioTile({required this.url});
  @override
  State<_AudioTile> createState() => _AudioTileState();
}

class _AudioTileState extends State<_AudioTile> {
  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;

  void _togglePlay() async {
    if (_playing) {
      await _player.stop();
      setState(() => _playing = false);
    } else {
      await _player.play(UrlSource(widget.url));
      setState(() => _playing = true);
      _player.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _playing = false);
      });
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: IconButton(
          icon: Icon(_playing ? Icons.stop : Icons.play_arrow),
          onPressed: _togglePlay,
        ),
        title: const Text('ملاحظة صوتية'),
        trailing: IconButton(
          icon: const Icon(Icons.share),
          onPressed: () => Share.share(widget.url),
        ),
      ),
    );
  }
} 