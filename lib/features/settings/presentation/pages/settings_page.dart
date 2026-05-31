import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:instagram_app/shared/components/constrained_scaffold.dart';


class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Reference the state management provider block setup globally
    final themeCubit = context.read<ThemeCubit>();

    return ConstrainedScaffold(
      appBar: AppBar(
        title: const Text("S E T T I N G S"),
        centerTitle: true,
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          
          // Theme layout modification node row block
          ListTile(
            title: Text(
              "Dark Mode",
              style: TextStyle(
                color: Theme.of(context).colorScheme.inversePrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: CupertinoSwitch(
              value: themeCubit.isDarkMode,
              onChanged: (value) => themeCubit.toggleTheme(),
            ),
          ),
        ],
      ),
    );
  }
}