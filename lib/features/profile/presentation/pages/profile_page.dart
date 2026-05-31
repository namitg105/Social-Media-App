//import 'package:cached_network_image/cached_network_image.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_app/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:instagram_app/features/post/presentation/cubits/post_cubit.dart' show PostCubit;
import 'package:instagram_app/features/post/presentation/cubits/post_states.dart';
import 'package:instagram_app/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:instagram_app/features/profile/presentation/cubits/profile_states.dart';
import 'package:instagram_app/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:instagram_app/features/profile/presentation/pages/follower_page.dart';
import 'package:instagram_app/shared/components/bio_box.dart';
import 'package:instagram_app/shared/components/constrained_scaffold.dart';
import 'package:instagram_app/shared/components/follow_button.dart';
import 'package:instagram_app/shared/components/post_tile.dart';
import 'package:instagram_app/shared/components/profile_stats.dart';


class ProfilePage extends StatefulWidget {
  final String uid;
  const ProfilePage({super.key, required this.uid});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final AuthCubit authCubit = context.read<AuthCubit>();
  late final ProfileCubit profileCubit = context.read<ProfileCubit>();

  late String currentUserId;
  late bool isOwnProfile;

  @override
  void initState() {
    super.initState();
    currentUserId = authCubit.currentUser!.uid;
    isOwnProfile = (widget.uid == currentUserId);
    profileCubit.fetchUserProfile(widget.uid);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        if (state is ProfileLoaded) {
          final user = state.profileUser;

          return ConstrainedScaffold(
            appBar: AppBar(
              title: Text(user.name),
              centerTitle: true,
              foregroundColor: Theme.of(context).colorScheme.primary,
              actions: [
                if (isOwnProfile)
                  IconButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditProfilePage(user: user),
                      ),
                    ),
                    icon: const Icon(Icons.settings),
                  ),
              ],
            ),
            body: ListView(
              children: [
                const SizedBox(height: 25),
                // Profile Image
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(60),
                    child: user.profileImageUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: user.profileImageUrl,
                            placeholder: (context, url) => const CircularProgressIndicator(),
                            errorWidget: (context, url, error) => const Icon(Icons.person, size: 60),
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,
                          )
                        : Icon(Icons.person, size: 120, color: Theme.of(context).colorScheme.primary),
                  ),
                ),
                const SizedBox(height: 10),
                // Email
                Center(
                  child: Text(
                    user.email,
                    style: TextStyle(color: Theme.of(context).colorScheme.primary),
                  ),
                ),
                const SizedBox(height: 25),
                // Stats (Posts, Followers, Following)
                BlocBuilder<PostCubit, PostState>(
                  builder: (context, postState) {
                    int postCount = 0;
                    if (postState is PostsLoaded) {
                      postCount = postState.posts.where((post) => post.userId == widget.uid).length;
                    }
                    return ProfileStats(
                      postCount: postCount,
                      followerCount: user.followers.length,
                      followingCount: user.following.length,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FollowerPage(
                            followers: user.followers,
                            following: user.following,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 25),
                // Follow / Unfollow Button
                if (!isOwnProfile)
                  FollowButton(
                    isFollowing: user.followers.contains(currentUserId),
                    onTap: () {
                      setState(() {
                        if (user.followers.contains(currentUserId)) {
                          user.followers.remove(currentUserId);
                        } else {
                          user.followers.add(currentUserId);
                        }
                      });
                      profileCubit.toggleFollow(currentUserId, widget.uid);
                    },
                  ),
                const SizedBox(height: 25),
                // Bio Box
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: BioBox(text: user.bio),
                ),
                const SizedBox(height: 25),
                // Individual User's Posts list
                BlocBuilder<PostCubit, PostState>(
                  builder: (context, postState) {
                    if (postState is PostsLoaded) {
                      final userPosts = postState.posts.where((post) => post.userId == widget.uid).toList();
                      return ListView.builder(
                        itemCount: userPosts.length,
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          final post = userPosts[index];
                          return PostTile(post: post);
                        },
                      );
                    } else if (postState is PostsLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else {
                      return const Center(child: Text("No posts found."));
                    }
                  },
                ),
              ],
            ),
          );
        } else if (state is ProfileLoading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        } else {
          return const Scaffold(body: Center(child: Text("Profile context could not load.")));
        }
      },
    );
  }
}