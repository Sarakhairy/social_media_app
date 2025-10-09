import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/home/domain/entities/post.dart';
import 'package:social_media_app/features/home/domain/repos/home_repo.dart';
import 'package:social_media_app/features/home/presentation/cubits/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeRepo homeRepo;
  List<Post> _allPosts = [];
  List<Post> get allPosts => _allPosts;

  HomeCubit({required this.homeRepo}) : super(HomeInitial());
  Future<void> postMessage(String message) async {
    try {
      emit(HomeLoading());
      await homeRepo.postMessage(message);
      loadAllPosts();
      emit(HomeLoaded());
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> loadAllPosts() async {
    try {
      emit(HomeLoaded());
      final allPosts = await homeRepo.getAllPosts();
      print('$allPosts ................');
      _allPosts = allPosts;
      emit(HomeLoaded());
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  List<Post> filterUserPosts(String uid) {
    return _allPosts.where((post) => post.uid==uid).toList();
  }
}
