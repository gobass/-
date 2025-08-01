import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:video_player/video_player.dart';
import 'package:video_generator_service.dart';

class AiSummaryScreen extends StatefulWidget {
  const AiSummaryScreen({super.key});

  @override
  State<AiSummaryScreen> createState() => _AiSummaryScreenState();
}

class _AiSummaryScreenState extends State<AiSummaryScreen> {
  List<Map<String, dynamic>> _weekMemories = [];
  bool _loading = false;
  bool _showTimeline = false;

  Future<void> _fetchWeekMemories() async {
    setState(() { _loading = true; _showTimeline = false; });
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('memories')
        .where('date', isGreaterThanOrEqualTo: weekAgo)
        .orderBy('date', descending: false)
        .get();
    _weekMemories = snap.docs.map((d) => d.data()).toList();
    setState(() { _loading = false; _showTimeline = true; });
  }

  Widget _buildMemoryTile(Map<String, dynamic> memory) {
    final type = memory['type'];
    final url = memory['url'];
    if (type == 'image') {
      return Image.network(url, fit: BoxFit.cover, height: 120);
    } else if (type == 'video') {
      return _VideoPreview(url: url);
    } else if (type == 'audio') {
      return const ListTile(
        leading: Icon(Icons.audiotrack),
        title: Text('ملاحظة صوتية'),
      );
    }
    return const SizedBox();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Summary')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _loading ? null : _fetchWeekMemories,
              child: _loading ? const CircularProgressIndicator() : const Text('شاهد ملخص أسبوعك'),
            ),
            const SizedBox(height: 32),
            if (_showTimeline)
              Expanded(
                child: _weekMemories.isEmpty
                    ? const Center(child: Text('لا يوجد ذكريات لهذا الأسبوع'))
                    : ListView.separated(
                        itemCount: _weekMemories.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (ctx, i) => _buildMemoryTile(_weekMemories[i]),
                      ),
              ),
            if (_showTimeline && _weekMemories.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24.0),
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final urls = _weekMemories.map((m) => m['url'] as String).toList();
                    final videoUrl = await VideoGeneratorService.generateWeeklySummaryVideo(urls);
                    if (videoUrl != null && mounted) {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('رابط الفيديو النهائي'),
                          content: Text(videoUrl),
                          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق'))],
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.download),
                  label: const Text('توليد فيديو ملخص الأسبوع (تجريبي)'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _VideoPreview extends StatefulWidget {
  final String url;
  const _VideoPreview({required this.url});
  @override
  State<_VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<_VideoPreview> {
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
    return _initialized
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
        : const Center(child: CircularProgressIndicator());
  }
} 