import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_app/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:instagram_app/shared/components/constrained_scaffold.dart';
import 'package:instagram_app/shared/components/user_tile.dart';


class FollowerPage extends StatelessWidget {
  final List<String> followers;
  final List<String> following;

  const FollowerPage({
    super.key,
    required this.followers,
    required this.following,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: ConstrainedScaffold(
        appBar: AppBar(
          bottom: TabBar(
            labelColor: Theme.of(context).colorScheme.inversePrimary,
            unselectedLabelColor: Theme.of(context).colorScheme.primary,
            indicatorColor: Theme.of(context).colorScheme.inversePrimary,
            tabs: const [
              Tab(text: "Followers"),
              Tab(text: "Following"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildUserList(followers, context),
            _buildUserList(following, context),
          ],
        ),
      ),
    );
  }

  // Nested user profiles dynamic future translation builder
  Widget _buildUserList(List<String> uids, BuildContext context) {
    if (uids.isEmpty) {
      return const Center(
        child: Text("No users discovered here."),
      );
    }

    return ListView.builder(
      itemCount: uids.length,
      itemBuilder: (context, index) {
        final uid = uids[index];

        return FutureBuilder(
          future: context.read<ProfileCubit>().getUserProfile(uid),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const ListTile(title: Text("Loading user entry..."));
            }

            if (snapshot.hasData && snapshot.data != null) {
              final user = snapshot.data!;
              return UserTile(user: user);
            }

            return const SizedBox.shrink();
          },
        );
      },
    );
  }
}