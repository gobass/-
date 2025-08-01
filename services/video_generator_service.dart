import 'package:http/http.dart' as http;
import 'dart:convert';

class VideoGeneratorService {
  /// أرسل قائمة روابط الصور والفيديوهات إلى سيرفر backend (Node.js/Firebase Functions)
  /// endpoint يجب أن ينشئ فيديو ويعيد رابط الفيديو النهائي
  static Future<String?> generateWeeklySummaryVideo(List<String> mediaUrls) async {
    // ضع رابط endpoint الخاص بك هنا
    const endpoint = 'https://your-backend-endpoint.com/generate-video';
    final response = await http.post(
      Uri.parse(endpoint),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'media': mediaUrls}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['videoUrl'];
    }
    return null;
  }
} 