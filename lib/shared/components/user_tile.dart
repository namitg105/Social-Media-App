import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:instagram_app/features/profile/domain/entities/profile_user.dart';
import 'package:instagram_app/features/profile/presentation/pages/profile_page.dart';


class UserTile extends StatelessWidget {
  final ProfileUser user;

  const UserTile({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(user.name, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.inversePrimary)),
      subtitle: Text(user.email, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: user.profileImageUrl.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: user.profileImageUrl,
                placeholder: (context, url) => const CircularProgressIndicator(),
                errorWidget: (context, url, error) => const Icon(Icons.person),
                width: 40,
                height: 40,
                fit: BoxFit.cover,
              )
            : Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
      ),
      trailing: Icon(Icons.arrow_forward_ios_rounded, color: Theme.of(context).colorScheme.primary, size: 16),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ProfilePage(uid: user.uid)),
      ),
    );
  }
}