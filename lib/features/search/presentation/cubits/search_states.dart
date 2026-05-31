import 'package:instagram_app/features/profile/domain/entities/profile_user.dart';

abstract class SearchState {}

// Initial
class SearchInitial extends SearchState {}

// Loading...
class SearchLoading extends SearchState {}

// Loaded
class SearchLoaded extends SearchState {
  final List<ProfileUser> users;
  SearchLoaded(this.users);
}

// Error
class SearchError extends SearchState {
  final String message;
  SearchError(this.message);
}