import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_media_app/features/home/domain/entities/comment.dart';
import 'package:social_media_app/features/home/domain/entities/post.dart';
import 'package:social_media_app/features/home/domain/repos/home_repo.dart';

class FirebaseHomeRepo extends HomeRepo {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
  @override
  Future<void> postMessage(String message) async {
    try {
      String uid = _auth.currentUser!.uid;
      final userDoc = await firebaseFirestore
          .collection('users')
          .doc(uid)
          .get();
      if (userDoc.exists) {
        final userData = userDoc.data();
        if (userData != null) {
          Post newPost = Post(
            id: '',
            uid: uid,
            name: userData['name'],
            email: userData['email'],
            message: message,
            timestamp: Timestamp.now(),
            likCount: 0,
            likedBy: [],
          );
          Map<String, dynamic> newPostMap = newPost.toMap();
          await firebaseFirestore.collection('Posts').add(newPostMap);
        }
      }
    } catch (e) {}
  }

  @override
  Future<List<Post>> getAllPosts() async {
    try {
      QuerySnapshot snapshot = await firebaseFirestore
          .collection('Posts')
          .orderBy('timestamp', descending: true)
          .get();
      return snapshot.docs.map((doc) => Post.fromDocument(doc)).toList();
    } catch (e) {
      print("error $e ........................");
      return [];
    }
  }

  @override
  Future<void> deletePost(String postId) async {
    try {
      await firebaseFirestore.collection('Posts').doc(postId).delete();
    } catch (e) {
      throw Exception('$e');
    }
  }

  @override
  Future<void> toggleLike(String postId) async {
    try {
      String uid = _auth.currentUser!.uid;
      DocumentReference postDoc = firebaseFirestore
          .collection("Posts")
          .doc(postId);
      await firebaseFirestore.runTransaction((transaction) async {
        DocumentSnapshot postSnapshot = await transaction.get(postDoc);
        List<String> likedBy = List<String>.from(postSnapshot['likedBy'] ?? []);
        int currentLikeCount = postSnapshot['likes'];
        if (!likedBy.contains(uid)) {
          likedBy.add(uid);
          currentLikeCount++;
        } else {
          likedBy.remove(uid);
          currentLikeCount--;
        }
        transaction.update(postDoc, {
          'likes': currentLikeCount,
          'likedBy': likedBy,
        });
      });
    } catch (e) {
      throw Exception(e);
    }
  }

  @override
  Future<void> addComment(String postId, message) async {
    try {
      String uid = _auth.currentUser!.uid;
      final userDoc = await firebaseFirestore
          .collection('users')
          .doc(uid)
          .get();
      final userData = userDoc.data();
      Comment newComment = Comment(
        postId: postId,
        email: userData!['email'],
        id: '',
        uid: uid,
        name: userData['name'],
        message: message,
        timestamp: Timestamp.now(),
      );
      Map<String, dynamic> newCommentMap = newComment.toMap();
      await firebaseFirestore.collection('Comments').add(newCommentMap);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<void> deleteComment(String commentId) async {
    try {
      await firebaseFirestore.collection('Comments').doc(commentId).delete();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<List<Comment>> getComments(String postId) async {
    try {
      QuerySnapshot snapshot = await firebaseFirestore
          .collection('Comments')
          .where("postId", isEqualTo: postId)
          .get();
      return snapshot.docs.map((doc) => Comment.fromDomcument(doc)).toList();
    } catch (e) {
      return [];
    }
  }
}
