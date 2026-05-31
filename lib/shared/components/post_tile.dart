import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_app/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:instagram_app/features/post/domain/entities/comment.dart';
import 'package:instagram_app/features/post/domain/entities/post.dart';
import 'package:instagram_app/features/post/presentation/cubits/post_cubit.dart';
import 'package:instagram_app/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:instagram_app/features/profile/presentation/pages/profile_page.dart';
import 'package:instagram_app/shared/components/comment_tile.dart';


class PostTile extends StatefulWidget {
  final Post post;
  const PostTile({super.key, required this.post});

  @override
  State<PostTile> createState() => _PostTileState();
}

class _PostTileState extends State<PostTile> {
  final commentController = TextEditingController();
  late final String currentUserId = context.read<AuthCubit>().currentUser!.uid;
  late final String currentUserName = context.read<AuthCubit>().currentUser!.name;

  // Confirmation deletion box pop model routine
  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Post"),
        content: const Text("Are you absolutely certain you want to remove this post record completely?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              context.read<PostCubit>().deletePost(widget.post.id);
              Navigator.pop(context);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Open Comment sheet editor logic
  void _openCommentBox() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Comment"),
        content: TextField(
          controller: commentController,
       decoration: const InputDecoration(hintText: "Enter your comment..."),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              if (commentController.text.isNotEmpty) {
                final newComment = Comment(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  postId: widget.post.id,
                  userId: currentUserId,
                  userName: currentUserName,
                  text: commentController.text.trim(),
                  timestamp: DateTime.now(),
                );
                context.read<PostCubit>().addComment(widget.post.id, newComment);
                commentController.clear();
              }
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isOwnPost = widget.post.userId == currentUserId;
    bool isLiked = widget.post.likes.contains(currentUserId);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondary, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row configuration block linking to owner profile details layout
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProfilePage(uid: widget.post.userId))),
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Row(
                children: [
                  FutureBuilder(
                    future: context.read<ProfileCubit>().getUserProfile(widget.post.userId),
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data?.profileImageUrl.isNotEmpty == true) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: CachedNetworkImage(imageUrl: snapshot.data!.profileImageUrl, width: 36, height: 36, fit: BoxFit.cover),
                        );
                      }
                      return Icon(Icons.person, color: Theme.of(context).colorScheme.primary);
                    },
                  ),
                  const SizedBox(width: 10),
                  Text(widget.post.userName, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.inversePrimary)),
                  const Spacer(),
                  if (isOwnPost) GestureDetector(onTap: _showDeleteDialog, child: Icon(Icons.delete_outline_rounded, color: Theme.of(context).colorScheme.primary)),
                ],
              ),
            ),
          ),
          
          // Image View configuration section
          CachedNetworkImage(
            imageUrl: widget.post.imageUrl,
            placeholder: (context, url) => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
            errorWidget: (context, url, error) => const Icon(Icons.broken_image_rounded),
            width: double.infinity,
            fit: BoxFit.cover,
          ),

          // Interactive controls panel tracking row updates 
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isLiked) {
                        widget.post.likes.remove(currentUserId);
                      } else {
                        widget.post.likes.add(currentUserId);
                      }
                    });
                    context.read<PostCubit>().toggleLikePost(widget.post.id, currentUserId);
                  },
                  child: Icon(isLiked ? Icons.favorite : Icons.favorite_border, color: isLiked ? Colors.red : Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(width: 5),
                Text(widget.post.likes.length.toString(), style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                const SizedBox(width: 20),
                GestureDetector(onTap: _openCommentBox, child: Icon(Icons.chat_bubble_outline_rounded, color: Theme.of(context).colorScheme.primary)),
                const SizedBox(width: 5),
                Text(widget.post.comments.length.toString(), style: TextStyle(color: Theme.of(context).colorScheme.primary)),
              ],
            ),
          ),

          // Text message section display
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15.0),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(text: "${widget.post.userName} ", style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.inversePrimary)),
                  TextSpan(text: widget.post.text, style: TextStyle(color: Theme.of(context).colorScheme.inversePrimary)),
                ],
              ),
            ),
          ),

          // Multi-node dynamic interior comment layout list map loop translation view block
          if (widget.post.comments.isNotEmpty)
            ListView.builder(
              itemCount: widget.post.comments.length,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemBuilder: (context, index) {
                final comment = widget.post.comments[index];
                return CommentTile(comment: comment);
              },
            ),
          const SizedBox(height: 15),
        ],
      ),
    );
  }
}