import 'package:instagram_app/features/post/domain/entities/post.dart';


abstract class PostState {}

// Initial
class PostInitial extends PostState {}

// General state loading
class PostsLoading extends PostState {}

// Uploading media asset block status
class PostsUploading extends PostState {}

// Successfully loaded state payload
class PostsLoaded extends PostState {
  final List<Post> posts;
  PostsLoaded(this.posts);
}

// Errored execution profile
class PostsError extends PostState {
  final String message;
  PostsError(this.message);
}