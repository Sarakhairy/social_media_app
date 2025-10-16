import 'package:social_media_app/features/home/domain/entities/comment.dart';
import 'package:social_media_app/features/home/domain/entities/post.dart';
import 'package:social_media_app/features/profile/domain/entities/profile_user.dart';

abstract class HomeRepo {
  Future<void> postMessage(String message);
  Future<List<Post>> getAllPosts();
  Future<void> deletePost(String postId);
  Future<void> toggleLike(String postId);
  Future<void> addComment(String postId, message);
  Future<void> deleteComment(String commentId);
  Future<List<Comment>> getComments(String postId);
  Future<void> reportUser(String postId, userId);
  Future<void> blockUser(String userId);
  Future<void> unblockUser(String blockedUserId);
  Future<List<String>> getBlockedUids();
  Future<void> followUser(String uid);
  Future<void> unFollowUser(String uid);
  Future<List<String>> getFollowerUids(String uid);
  Future<List<String>> getFollowingUids(String uid);
  Future<List<ProfileUser>> searchUsers(String searchTerm);
}
