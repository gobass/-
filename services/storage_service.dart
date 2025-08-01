import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart';

class StorageService {
  static final _storage = FirebaseStorage.instance;

  static Future<String?> uploadFile(File file, String folder) async {
    try {
      final fileName = basename(file.path);
      final ref = _storage.ref().child('$folder/$fileName');
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }
} 