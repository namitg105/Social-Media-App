import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:instagram_app/features/search/presentation/cubits/search_cubit.dart';
import 'package:instagram_app/features/search/presentation/cubits/search_states.dart';
import 'package:instagram_app/shared/components/constrained_scaffold.dart';
import 'package:instagram_app/shared/components/user_tile.dart';


class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final searchController = TextEditingController();
  late final SearchCubit searchCubit = context.read<SearchCubit>();

  @override
  void initState() {
    super.initState();
    // Add dynamic textual string character stream updates sync handler
    searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = searchController.text.trim();
    searchCubit.searchUsers(query);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedScaffold(
      appBar: AppBar(
        title: TextField(
          controller: searchController,
         decoration:  InputDecoration(
            hintText: "Search users...",
            hintStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
            border: InputBorder.none,
          ),
          style: TextStyle(color: Theme.of(context).colorScheme.inversePrimary),
        ),
      ),
      body: BlocBuilder<SearchCubit, SearchState>(
        builder: (context, state) {
          // Loaded results display evaluation
          if (state is SearchLoaded) {
            final users = state.users;

            if (users.isEmpty) {
              return const Center(
                child: Text("No users discovered matching criteria."),
              );
            }

            return ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return UserTile(user: user);
              },
            );
          } 
          // Loading verification context handling
          else if (state is SearchLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } 
          // Structural layout fault detection interface layout configuration
          else if (state is SearchError) {
            return Center(
              child: Text(state.message),
            );
          } 
          // Fallback view state context layout initialization
          else {
            return const Center(
              child: Text("Begin searching profiles configuration matching queries."),
            );
          }
        },
      ),
    );
  }
}