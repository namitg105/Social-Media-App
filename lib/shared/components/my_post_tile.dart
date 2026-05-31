import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_app/features/post/domain/entities/post.dart';
import 'package:instagram_app/features/post/presentation/cubits/post_cubit.dart';
import '../../../features/auth/presentation/cubits/auth_cubit.dart';

class MyPostTile extends StatelessWidget {
  final Post post;

  const MyPostTile({
    super.key,
    required this.post,
  });

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.read<AuthCubit>().currentUser?.uid;
    final isLiked = post.likes.contains(currentUserId);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Metadata Row & Post Deletion Option [2:06:06]
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                post.userName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (currentUserId == post.userId)
                IconButton(
                  onPressed: () => context.read<PostCubit>().deletePost(post.id),
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                ),
            ],
          ),
          
          const SizedBox(height: 15),

          // Uploaded Media Placeholder Asset Box
          if (post.imageUrl.isNotEmpty)
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.image, size: 50), // Real implementation uses cached network imagery later
            ),

          const SizedBox(height: 15),

          // Core Body Description Caption
          Text(post.text),

          const SizedBox(height: 10),

          // Social Interactivity Footer Hub (Likes & Comments Count Row) [2:13:33]
          Row(
            children: [
              IconButton(
                onPressed: () {
                  // Connects down to the underlying like toggle engine properties
                },
                icon: Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: isLiked ? Colors.red : Colors.grey,
                ),
              ),
              Text('${post.likes.length} likes'),
              
              const SizedBox(width: 20),
              
              IconButton(
                onPressed: () {
                  // Triggers separate contextual feedback modal layers
                },
                icon: const Icon(Icons.comment_outlined),
              ),
              const Text('Comments'),
            ],
          )
        ],
      ),
    );
  }
}