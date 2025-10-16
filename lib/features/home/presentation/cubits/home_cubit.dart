import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
  List<Post> _followingPosts = [];
  List<Post> get allPosts => _allPosts;
  List<Post> get followingPosts => _followingPosts;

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
      loadFollowingPosts();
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

  Future<void> loadFollowingPosts() async {
    String currentUid = FirebaseAuth.instance.currentUser!.uid;
    try {
      emit(HomeLoading());
      final followingUserIds = await homeRepo.getFollowingUids(currentUid);
      _followingPosts = _allPosts
          .where((post) => followingUserIds.contains(post.uid))
          .toList();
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
    final likedCountsOriginal = _likeCounts;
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
      _likeCounts = likedCountsOriginal;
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

  final Map<String, List<String>> _followers = {};
  final Map<String, List<String>> _following = {};
  final Map<String, int> _followerCount = {};
  final Map<String, int> _followingCount = {};
  int getFollowerCount(String uid) => _followerCount[uid] ?? 0;
  int getFollowingCount(String uid) => _followingCount[uid] ?? 0;
  Future<void> loadUserFollowers(String uid) async {
    final listOfFollowerUids = await homeRepo.getFollowerUids(uid);
    _followers[uid] = listOfFollowerUids;
    _followerCount[uid] = listOfFollowerUids.length;
  }

  Future<void> loadUserFollowing(String uid) async {
    final listOfFollowingUids = await homeRepo.getFollowingUids(uid);
    _following[uid] = listOfFollowingUids;
    _followingCount[uid] = listOfFollowingUids.length;
  }

  Future<void> followUser(String targetUserId) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
    _following.putIfAbsent(currentUserId, () => []);
    _followers.putIfAbsent(targetUserId, () => []);
    if (!_followers[targetUserId]!.contains(currentUserId)) {
      _followers[targetUserId]?.add(currentUserId);
      _followerCount[targetUserId] = (_followerCount[targetUserId] ?? 0) + 1;
      _following[currentUserId]?.add(targetUserId);
      _followingCount[currentUserId] =
          (_followingCount[currentUserId] ?? 0) + 1;
    }
    try {
      await homeRepo.followUser(targetUserId);
      await loadUserFollowers(targetUserId);
      await loadUserFollowing(currentUserId);
    } catch (e) {
      _followers[targetUserId]?.remove(currentUserId);
      _followerCount[targetUserId] = (_followerCount[targetUserId] ?? 0) - 1;
      _following[currentUserId]?.remove(targetUserId);
      _followingCount[currentUserId] =
          (_followingCount[currentUserId] ?? 0) - 1;
    }
  }

  Future<void> unfollowUser(String targetUserId) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
    _following.putIfAbsent(currentUserId, () => []);
    _followers.putIfAbsent(targetUserId, () => []);
    if (_followers[targetUserId]!.contains(currentUserId)) {
      _followers[targetUserId]?.remove(currentUserId);
      _followerCount[targetUserId] = (_followerCount[targetUserId] ?? 1) - 1;
      _following[currentUserId]?.remove(targetUserId);
      _followingCount[currentUserId] =
          (_followingCount[currentUserId] ?? 1) - 1;
    }
    try {
      await homeRepo.unFollowUser(targetUserId);
      await loadUserFollowers(targetUserId);
      await loadUserFollowing(currentUserId);
    } catch (e) {
      _followers[targetUserId]?.add(currentUserId);
      _followerCount[targetUserId] = (_followerCount[targetUserId] ?? 0) + 1;
      _following[currentUserId]?.add(targetUserId);
      _followingCount[currentUserId] =
          (_followingCount[currentUserId] ?? 0) + 1;
    }
  }

  bool isFollowing(String uid) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
    return _followers[uid]?.contains(currentUserId) ?? false;
  }

  final Map<String, List<ProfileUser>> _followersProfile = {};
  final Map<String, List<ProfileUser>> _followingProfile = {};
  List<ProfileUser> getListOfFollowersProfile(String uid) =>
      _followersProfile[uid] ?? [];
  List<ProfileUser> getListOfFollowingProfile(String uid) =>
      _followingProfile[uid] ?? [];
  Future<void> loadUserFollowerProfiles(String uid) async {
    try {
      final followerIds = await homeRepo.getFollowerUids(uid);
      List<ProfileUser> followerProfiles = [];
      for (String followerId in followerIds) {
        ProfileUser? followerProfile = await FirebaseProfileRepo()
            .fetchUserProfile(followerId);
        if (followerProfile != null) {
          followerProfiles.add(followerProfile);
        }
      }
      _followersProfile[uid] = followerProfiles;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> loadUserFollowingProfiles(String uid) async {
    try {
      final followingIds = await homeRepo.getFollowingUids(uid);
      List<ProfileUser> followingProfiles = [];
      for (String followingId in followingIds) {
        ProfileUser? followingProfile = await FirebaseProfileRepo()
            .fetchUserProfile(followingId);
        if (followingProfile != null) {
          followingProfiles.add(followingProfile);
        }
      }
      _followingProfile[uid] = followingProfiles;
    } catch (e) {
      throw Exception(e);
    }
  }

  List<ProfileUser> _searchResults = [];
  List<ProfileUser> get searchReult => _searchResults;
  Future<void> searchUsers(String searchTerm) async {
    try {
      emit(HomeLoading());
      final results = await homeRepo.searchUsers(searchTerm);
      _searchResults = results;
      emit(HomeLoaded());
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}
