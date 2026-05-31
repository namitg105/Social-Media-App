import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_app/features/auth/data/firebase_auth_repo.dart';
import 'package:instagram_app/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:instagram_app/features/auth/presentation/cubits/auth_states.dart';
import 'package:instagram_app/features/auth/presentation/pages/auth_page.dart';
import 'package:instagram_app/features/post/data/firebase_post_repo.dart';
import 'package:instagram_app/features/post/presentation/cubits/post_cubit.dart';
import 'package:instagram_app/features/post/presentation/pages/home_page.dart';
import 'package:instagram_app/features/profile/data/firebase_profile_repo.dart';
import 'package:instagram_app/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:instagram_app/features/search/data/firebase_search_repo.dart';
import 'package:instagram_app/features/search/presentation/cubits/search_cubit.dart';
import 'package:instagram_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:instagram_app/features/storage/data/firebase_storage_repo.dart';


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Initialize Firebase repositories
    final authRepo = FirebaseAuthRepo();
    final profileRepo = FirebaseProfileRepo();
    final storageRepo = FirebaseStorageRepo();
    final postRepo = FirebasePostRepo();
    final searchRepo = FirebaseSearchRepo();

    // 2. Provide multiple cubits globally to the application
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (context) => AuthCubit(authRepo: authRepo)..checkAuth(),
        ),
        BlocProvider<ProfileCubit>(
          create: (context) => ProfileCubit(
            profileRepo: profileRepo,
            storageRepo: storageRepo,
          ),
        ),
        BlocProvider<PostCubit>(
          create: (context) => PostCubit(
            postRepo: postRepo,
            storageRepo: storageRepo,
          ),
        ),
        BlocProvider<SearchCubit>(
          create: (context) => SearchCubit(searchRepo: searchRepo),
        ),
        BlocProvider<ThemeCubit>(
          create: (context) => ThemeCubit(),
        ),
      ],
      // 3. Listen to the global theme configuration
      child: BlocBuilder<ThemeCubit, ThemeData>(
        builder: (context, currentTheme) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: currentTheme,
            // 4. Consume Auth states to redirect user appropriately
            home: BlocConsumer<AuthCubit, AuthState>(
              builder: (context, authState) {
                if (authState is Authenticated) {
                  return const HomePage();
                }
                
                if (authState is AuthLoading) {
                  return const Scaffold(
                    body: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                // Default state if unauthenticated or error occurs
                return const AuthPage();
              },
              listener: (context, authState) {
                if (authState is AuthError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(authState.message)),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}