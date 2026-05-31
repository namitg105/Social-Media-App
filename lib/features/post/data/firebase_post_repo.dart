import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:instagram_app/features/post/domain/entities/comment.dart';
import 'package:instagram_app/features/post/domain/entities/post.dart';
import 'package:instagram_app/features/post/domain/repos/post_repository.dart';


class FirebasePostRepo implements PostRepo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late final CollectionReference _postsCollection = _firestore.collection('posts');

  @override
  Future<List<Post>> fetchAllPosts() async {
    try {
      // Fetch latest posts ordered chronologically
      final snapshot = await _postsCollection.orderBy('timestamp', descending: true).get();
      return snapshot.docs.map((doc) => Post.fromJson(doc.data() as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception("Failed to fetch all posts from database: $e");
    }
  }

  @override
  Future<void> createPost(Post post) async {
    try {
      await _postsCollection.doc(post.id).set(post.toJson());
    } catch (e) {
      throw Exception("Failed to create the post profile record: $e");
    }
  }

  @override
  Future<void> deletePost(String postId) async {
    try {
      await _postsCollection.doc(postId).delete();
    } catch (e) {
      throw Exception("Failed to delete requested post document entry: $e");
    }
  }

  @override
  Future<void> toggleLikePost(String postId, String userId) async {
    try {
      final postDoc = await _postsCollection.doc(postId).get();
      if (postDoc.exists) {
        final post = Post.fromJson(postDoc.data() as Map<String, dynamic>);
        
        if (post.likes.contains(userId)) {
          post.likes.remove(userId);
        } else {
          post.likes.add(userId);
        }

        await _postsCollection.doc(postId).update({'likes': post.likes});
      }
    } catch (e) {
      throw Exception("Failed to perform toggle operation update on likes: $e");
    }
  }

  @override
  Future<void> addComment(String postId, Comment comment) async {
    try {
      final postDoc = await _postsCollection.doc(postId).get();
      if (postDoc.exists) {
        final post = Post.fromJson(postDoc.data() as Map<String, dynamic>);
        post.comments.add(comment);

        await _postsCollection.doc(postId).update({
          'comments': post.comments.map((c) => c.toJson()).toList(),
        });
      }
    } catch (e) {
      throw Exception("Failed to submit comment object: $e");
    }
  }

  @override
  Future<void> deleteComment(String postId, String commentId) async {
    try {
      final postDoc = await _postsCollection.doc(postId).get();
      if (postDoc.exists) {
        final post = Post.fromJson(postDoc.data() as Map<String, dynamic>);
        post.comments.removeWhere((c) => c.id == commentId);

        await _postsCollection.doc(postId).update({
          'comments': post.comments.map((c) => c.toJson()).toList(),
        });
      }
    } catch (e) {
      throw Exception("Failed to extract target comment entry: $e");
    }
  }
}