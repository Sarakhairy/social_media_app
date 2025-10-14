import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:social_media_app/features/home/domain/entities/comment.dart';
import 'package:social_media_app/features/home/domain/entities/post.dart';
import 'package:social_media_app/features/home/domain/repos/home_repo.dart';
import 'package:social_media_app/features/home/presentation/cubits/home_state.dart';
import 'package:social_media_app/features/profile/data/firebase_profile_repo.dart';
import 'package:social_media_app/features/profile/domain/entities/profile_user.dart';
import 'package:social_media_app/features/profile/domain/repos/profile_repo.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeRepo homeRepo;
  final ProfileRepo profileRepo = FirebaseProfileRepo();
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
      final blockUserIds = await homeRepo.getBlockedUids();
      _allPosts = allPosts
          .where((post) => !blockUserIds.contains(post.uid))
          .toList();
      initializeLikeMap();
      emit(HomeLoaded());
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  List<Post> filterUserPosts(String uid) {
    return _allPosts.where((post) => post.uid == uid).toList();
  }

  Future<void> deletePost(String postId) async {
    try {
      emit(HomeLoading());
      await homeRepo.deletePost(postId);
      loadAllPosts();
      emit(HomeLoaded());
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  List<String> _likedPosts = [];
  Map<String, int> _likeCounts = {};
  bool isPostLikedByCurrentUser(String postId) => _likedPosts.contains(postId);
  int getLikeCount(String postId) => _likeCounts[postId] ?? 0;
  void initializeLikeMap() {
    final currentUserID = FirebaseAuth.instance.currentUser!.uid;
    _likedPosts.clear();
    for (var post in _allPosts) {
      _likeCounts[post.id] = post.likCount;
      if (post.likedBy.contains(currentUserID)) {
        _likedPosts.add(post.id);
      }
    }
  }

  Future<void> toggleLike(String postId) async {
    final likedPostsOriginal = _likedPosts;
    final _likedCountsOriginal = _likeCounts;
    if (_likedPosts.contains(postId)) {
      _likedPosts.remove(postId);
      _likeCounts[postId] = (_likeCounts[postId] ?? 0) - 1;
    } else {
      _likedPosts.add(postId);
      _likeCounts[postId] = (_likeCounts[postId] ?? 0) + 1;
    }
    try {
      await homeRepo.toggleLike(postId);
    } catch (e) {
      _likedPosts = likedPostsOriginal;
      _likeCounts = _likedCountsOriginal;
    }
  }

  final Map<String, List<Comment>> _comments = {};
  List<Comment> getCommets(String postId) => _comments[postId] ?? [];
  Future<void> loadComments(String postId) async {
    final allComments = await homeRepo.getComments(postId);
    _comments[postId] = allComments;
  }

  Future<void> addComment(String postId, String message) async {
    try {
      emit(HomeLoading());
      await homeRepo.addComment(postId, message);
      await loadComments(postId);
      emit(HomeLoaded());
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> deleteComment(String commentId, postId) async {
    await homeRepo.deleteComment(commentId);
    await loadComments(postId);
  }

  List<ProfileUser> _blockedUsers = [];
  List<ProfileUser> get blockedUsers => _blockedUsers;
  Future<void> loadBlockedUsers() async {
    final blockedUserIds = await homeRepo.getBlockedUids();
    final blockedUsersData = await Future.wait(
      blockedUserIds.map((id) => profileRepo.fetchUserProfile(id)),
    );
    _blockedUsers = blockedUsersData.whereType<ProfileUser>().toList();
  }

  Future<void> blockUser(String userId) async {
    await homeRepo.blockUser(userId);
    await loadBlockedUsers();
    await loadAllPosts();
  }

  Future<void> unblockUser(String blockedUserId) async {
    try {
      emit(HomeLoading());
      await homeRepo.unblockUser(blockedUserId);
      await loadBlockedUsers();
      await loadAllPosts();
      emit(HomeLoaded());
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> reportUser(String postId, userId) async {
    await homeRepo.reportUser(postId, userId);
  }

}
