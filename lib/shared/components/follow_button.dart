import 'package:flutter/material.dart';

class FollowButton extends StatelessWidget {
  final bool isFollowing;
  final void Function()? onTap;

  const FollowButton({
    super.key,
    required this.isFollowing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0),
      child: MaterialButton(
        onPressed: onTap,
        padding: const EdgeInsets.all(25),
        color: isFollowing 
            ? Theme.of(context).colorScheme.secondary 
            : Colors.blue,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Center(
          child: Text(
            isFollowing ? "Unfollow" : "Follow",
            style: TextStyle(
              color: isFollowing 
                  ? Theme.of(context).colorScheme.inversePrimary 
                  : Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}