import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:instagram_app/features/profile/domain/entities/profile_user.dart';
import 'package:instagram_app/features/profile/domain/repos/profile_repository.dart';


class FirebaseProfileRepo implements ProfileRepo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<ProfileUser?> fetchUserProfile(String uid) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();

      if (userDoc.exists && userDoc.data() != null) {
        return ProfileUser.fromJson(userDoc.data()!);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> updateProfile(ProfileUser updatedProfile) async {
    try {
      await _firestore
          .collection('users')
          .doc(updatedProfile.uid)
          .update(updatedProfile.toJson());
    } catch (e) {
      throw Exception("Failed to update profile: $e");
    }
  }

  @override
  Future<void> toggleFollow(String currentUid, String targetUid) async {
    try {
      final currentDoc = await _firestore.collection('users').doc(currentUid).get();
      final targetDoc = await _firestore.collection('users').doc(targetUid).get();

      if (currentDoc.exists && targetDoc.exists) {
        List<String> currentFollowing = List<String>.from(currentDoc.data()?['following'] ?? []);
        List<String> targetFollowers = List<String>.from(targetDoc.data()?['followers'] ?? []);

        // Unfollow
        if (currentFollowing.contains(targetUid)) {
          currentFollowing.remove(targetUid);
          targetFollowers.remove(currentUid);
        } 
        // Follow
        else {
          currentFollowing.add(targetUid);
          targetFollowers.add(currentUid);
        }

        // Update both profiles in Firestore simultaneously
        await _firestore.collection('users').doc(currentUid).update({'following': currentFollowing});
        await _firestore.collection('users').doc(targetUid).update({'followers': targetFollowers});
      }
    } catch (e) {
      throw Exception("Failed to toggle follow: $e");
    }
  }
}