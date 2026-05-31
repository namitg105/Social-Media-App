import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:instagram_app/features/storage/domain/storage_repo.dart';


class FirebaseStorageRepo implements StorageRepo {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /*
    PROFILE IMAGES HELPER METHODS
  */

  @override
  Future<String?> uploadProfileImageMobile(String path, String fileName) async {
    return _uploadFile(path, 'profile_images/$fileName');
  }

  @override
  Future<String?> uploadProfileImageWeb(Uint8List bytes, String fileName) async {
    return _uploadBytes(bytes, 'profile_images/$fileName');
  }

  /*
    POST IMAGES HELPER METHODS
  */

  @override
  Future<String?> uploadPostImageMobile(String path, String fileName) async {
    return _uploadFile(path, 'post_images/$fileName');
  }

  @override
  Future<String?> uploadPostImageWeb(Uint8List bytes, String fileName) async {
    return _uploadBytes(bytes, 'post_images/$fileName');
  }

  /*
    CORE UPLOAD UTILITIES
  */

  // Mobile implementation utilizing File paths
  Future<String?> _uploadFile(String path, String storagePath) async {
    try {
      final file = File(path);
      final ref = _storage.ref().child(storagePath);
      final uploadTask = await ref.putFile(file);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  // Web implementation utilizing raw data bytes
  Future<String?> _uploadBytes(Uint8List bytes, String storagePath) async {
    try {
      final ref = _storage.ref().child(storagePath);
      final uploadTask = await ref.putData(bytes);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }
}