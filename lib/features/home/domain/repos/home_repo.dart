import 'package:social_media_app/features/home/domain/entities/post.dart';

abstract class HomeRepo {
  Future<void> postMessage(String message);
  Future<List<Post>> getAllPosts();
  Future<void> deletePost(String postId);
  Future<void> toggleLike(String postId);
}
