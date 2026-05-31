import 'package:flutter/material.dart';

class ProfileStats extends StatelessWidget {
  final int postCount;
  final int followerCount;
  final int followingCount;
  final void Function()? onTap;

  const ProfileStats({
    super.key,
    required this.postCount,
    required this.followerCount,
    required this.followingCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    var textStyleWidget = TextStyle(color: Theme.of(context).colorScheme.primary);
    var countStyleWidget = TextStyle(
      color: Theme.of(context).colorScheme.inversePrimary,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    );

    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Posts column block entry
          Column(
            children: [
              Text(postCount.toString(), style: countStyleWidget),
              Text("Posts", style: textStyleWidget),
            ],
          ),
          const SizedBox(width: 50),

          // Followers tracking segment configuration block
          Column(
            children: [
              Text(followerCount.toString(), style: countStyleWidget),
              Text("Followers", style: textStyleWidget),
            ],
          ),
          const SizedBox(width: 50),

          // Following tracking segment configuration block
          Column(
            children: [
              Text(followingCount.toString(), style: countStyleWidget),
              Text("Following", style: textStyleWidget),
            ],
          ),
        ],
      ),
    );
  }
}