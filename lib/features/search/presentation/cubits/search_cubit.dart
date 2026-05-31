import 'package:flutter_bloc/flutter_bloc.dart';



import 'package:instagram_app/features/search/domain/search_repo.dart';
import 'package:instagram_app/features/search/presentation/cubits/search_states.dart';


class SearchCubit extends Cubit<SearchState> {
  final SearchRepo searchRepo;

  SearchCubit({required this.searchRepo}) : super(SearchInitial());

  // Execute query match search algorithm
  Future<void> searchUsers(String query) async {
    if (query.isEmpty) {
      emit(SearchInitial());
      return;
    }

    try {
      emit(SearchLoading());
      final users = await searchRepo.searchUsers(query);
      emit(SearchLoaded(users));
    } catch (e) {
      emit(SearchError("Search transaction aborted due to exception context: $e"));
    }
  }
}