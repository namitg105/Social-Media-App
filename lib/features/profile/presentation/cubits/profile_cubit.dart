import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_app/features/profile/domain/entities/profile_user.dart';

import 'package:instagram_app/features/profile/domain/repos/profile_repository.dart' show ProfileRepo;
import 'package:instagram_app/features/profile/presentation/cubits/profile_states.dart';
import 'package:instagram_app/features/storage/domain/storage_repo.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepo profileRepo;
  final StorageRepo storageRepo;

  ProfileCubit({
    required this.profileRepo,
    required this.storageRepo,
  }) : super(ProfileInitial());

  // Fetch single user profile (Useful for page layout)
  Future<void> fetchUserProfile(String uid) async {
    try {
      emit(ProfileLoading());
      final user = await profileRepo.fetchUserProfile(uid);

      if (user != null) {
        emit(ProfileLoaded(user));
      } else {
        emit(ProfileError("User profile data not found."));
      }
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  // Return user profile asynchronously (Useful for dynamically displaying inside lists/builders)
  Future<ProfileUser?> getUserProfile(String uid) async {
    return await profileRepo.fetchUserProfile(uid);
  }

  // Update bio and profile image
  Future<void> updateProfile({
    required String uid,
    String? newBio,
    String? mobileImagePath,
    Uint8List? webImageBytes,
  }) async {
    try {
      emit(ProfileLoading());
      final currentUser = await profileRepo.fetchUserProfile(uid);

      if (currentUser != null) {
        String? imageDownloadUrl;

        // Ensure there is an image to upload to storage
        if (mobileImagePath != null) {
          imageDownloadUrl = await storageRepo.uploadProfileImageMobile(mobileImagePath, uid);
        } else if (webImageBytes != null) {
          imageDownloadUrl = await storageRepo.uploadProfileImageWeb(webImageBytes, uid);
        }

        // Create updated profile user matching previous fields
        final updatedProfile = currentUser.copyWith(
          newBio: newBio ?? currentUser.bio,
          newProfileImageUrl: imageDownloadUrl ?? currentUser.profileImageUrl,
        );

        await profileRepo.updateProfile(updatedProfile);
        await fetchUserProfile(uid);
      }
    } catch (e) {
      emit(ProfileError("Profile update failed: $e"));
    }
  }

  // Optimistic follow toggle routine
  Future<void> toggleFollow(String currentUid, String targetUid) async {
    try {
      await profileRepo.toggleFollow(currentUid, targetUid);
    } catch (e) {
      emit(ProfileError("Follow toggle sync issue: $e"));
    }
  }
}