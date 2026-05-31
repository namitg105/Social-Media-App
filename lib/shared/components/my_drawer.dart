import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_app/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:instagram_app/features/profile/presentation/pages/profile_page.dart';
import 'package:instagram_app/features/search/presentation/pages/search_page.dart';
import 'package:instagram_app/features/settings/presentation/pages/settings_page.dart';
import 'package:instagram_app/shared/components/my_drawer_tile.dart';


class MyDrawer extends StatelessWidget {
  const MyDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.read<AuthCubit>().currentUser!.uid;

    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            children: [
              const SizedBox(height: 50),
              // App Logo placeholder Icon
              Icon(
                Icons.bubble_chart_rounded,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 30),
              Divider(color: Theme.of(context).colorScheme.secondary),
              const SizedBox(height: 10),

              // Home Tile Link
              MyDrawerTile(
                title: "H O M E",
                icon: Icons.home_rounded,
                onTap: () => Navigator.pop(context),
              ),

              // Profile Tile Link
              MyDrawerTile(
                title: "P R O F I L E",
                icon: Icons.person_rounded,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ProfilePage(uid: currentUserId)),
                  );
                },
              ),

              // Search Tile Link
              MyDrawerTile(
                title: "S E A R C H",
                icon: Icons.search_rounded,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SearchPage()),
                  );
                },
              ),

              // Settings Tile Link
              MyDrawerTile(
                title: "S E T T I N G S",
                icon: Icons.settings_rounded,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SettingsPage()),
                  );
                },
              ),

              const Spacer(),

              // Logout Execution structural item
              MyDrawerTile(
                title: "L O G O U T",
                icon: Icons.logout_rounded,
                onTap: () => context.read<AuthCubit>().logout(),
              ),
              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}