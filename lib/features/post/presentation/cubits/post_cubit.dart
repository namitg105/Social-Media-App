import 'package:flutter_bloc/flutter_bloc.dart';




import 'package:instagram_app/features/post/domain/entities/comment.dart';
import 'package:instagram_app/features/post/domain/entities/post.dart';
import 'package:instagram_app/features/post/domain/repos/post_repository.dart';
import 'package:instagram_app/features/post/presentation/cubits/post_states.dart';
import 'package:instagram_app/features/storage/domain/storage_repo.dart';


class PostCubit extends Cubit<PostState> {
  final PostRepo postRepo;
  final StorageRepo storageRepo;

  PostCubit({
    required this.postRepo,
    required this.storageRepo,
  }) : super(PostInitial());

  // Fetch all posts feed directly
  Future<void> fetchAllPosts() async {
    try {
      emit(PostsLoading());
      final posts = await postRepo.fetchAllPosts();
      emit(PostsLoaded(posts));
    } catch (e) {
      emit(PostsError("Failed to fetch posts: $e"));
    }
  }

  // Create a new image post routine
  Future<void> createPost(Post post, {String? mobileImagePath, dynamic webImageBytes}) async {
    try {
      emit(PostsUploading());
      String? imageUrl;

      // Handle file uploads based on platform formats
      if (mobileImagePath != null) {
        imageUrl = await storageRepo.uploadPostImageMobile(mobileImagePath, post.id);
      } else if (webImageBytes != null) {
        imageUrl = await storageRepo.uploadPostImageWeb(webImageBytes, post.id);
      }

      final finalPost = post.copyWith(imageUrl: imageUrl);
      await postRepo.createPost(finalPost);
      await fetchAllPosts();
    } catch (e) {
      emit(PostsError("Failed to produce target post allocation: $e"));
    }
  }

  // Delete matching post document
  Future<void> deletePost(String postId) async {
    try {
      await postRepo.deletePost(postId);
      await fetchAllPosts();
    } catch (e) {
      emit(PostsError("Post exclusion failure encountered: $e"));
    }
  }

  // Toggle active like entries directly
  Future<void> toggleLikePost(String postId, String userId) async {
    try {
      await postRepo.toggleLikePost(postId, userId);
    } catch (e) {
      emit(PostsError("Error updates managing likes processing: $e"));
    }
  }

  // Inject a comment tracking node 
  Future<void> addComment(String postId, Comment comment) async {
    try {
      await postRepo.addComment(postId, comment);
      await fetchAllPosts();
    } catch (e) {
      emit(PostsError("Comment additions operation fault: $e"));
    }
  }

  // Remove tracking node configurations for specific comment instances
  Future<void> deleteComment(String postId, String commentId) async {
    try {
      await postRepo.deleteComment(postId, commentId);
      await fetchAllPosts();
    } catch (e) {
      emit(PostsError("Failed to remove requested comment tracking sequence: $e"));
    }
  }
}