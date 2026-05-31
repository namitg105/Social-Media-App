import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_app/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:instagram_app/features/post/domain/entities/comment.dart';
import 'package:instagram_app/features/post/presentation/cubits/post_cubit.dart';


class CommentTile extends StatelessWidget {
  final Comment comment;
  const CommentTile({super.key, required this.comment});

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.read<AuthCubit>().currentUser!.uid;
    bool isOwnComment = comment.userId == currentUserId;

    // Show comment specific deletion conformation prompt box
    void showDeleteDialog() {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Delete Comment"),
          content: const Text("Are you completely certain you want to erase this specific comment entry?"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            TextButton(
              onPressed: () {
                context.read<PostCubit>().deleteComment(comment.postId, comment.id);
                Navigator.pop(context);
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 5.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "${comment.userName} ",
                    style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.inversePrimary),
                  ),
                  TextSpan(
                    text: comment.text,
                    style: TextStyle(color: Theme.of(context).colorScheme.inversePrimary),
                  ),
                ],
              ),
            ),
          ),
          if (isOwnComment)
            GestureDetector(
              onTap: showDeleteDialog,
              child: Icon(
                Icons.more_horiz_rounded,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
        ],
      ),
    );
  }
}