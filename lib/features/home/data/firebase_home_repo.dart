import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_media_app/features/home/domain/entities/comment.dart';
import 'package:social_media_app/features/home/domain/entities/post.dart';
import 'package:social_media_app/features/home/domain/repos/home_repo.dart';
import 'package:social_media_app/features/profile/domain/entities/profile_user.dart';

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
    } catch (e) {
      throw Exception(e);
    }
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

  @override
  Future<void> reportUser(String postId, userId) async {
    final currentUserId = _auth.currentUser!.uid;
    final report = {
      'reportedBy': currentUserId,
      'messageId': postId,
      'messageOwnerId': userId,
      'timestamp': FieldValue.serverTimestamp(),
    };
    await firebaseFirestore.collection('Reports').add(report);
  }

  @override
  Future<void> blockUser(String userId) async {
    final currentUserId = _auth.currentUser!.uid;
    await firebaseFirestore
        .collection('Users')
        .doc(currentUserId)
        .collection('BlockedUsers')
        .doc(userId)
        .set({});
  }

  @override
  Future<void> unblockUser(String blockedUserId) async {
    final currentUserId = _auth.currentUser!.uid;
    await firebaseFirestore
        .collection('Users')
        .doc(currentUserId)
        .collection('BlockedUsers')
        .doc(blockedUserId)
        .delete();
  }

  @override
  Future<List<String>> getBlockedUids() async {
    final currentUserId = _auth.currentUser!.uid;
    final snapshot = await firebaseFirestore
        .collection('Users')
        .doc(currentUserId)
        .collection("BlockedUsers")
        .get();
    return snapshot.docs.map((doc) => doc.id).toList();
  }

  Future<void> deleteUser(String uid) async {
    final firestore = FirebaseFirestore.instance;

    WriteBatch deleteBatch = firestore.batch();

    DocumentReference userDoc = firestore.collection("Users").doc(uid);
    deleteBatch.delete(userDoc);

    QuerySnapshot userPosts = await firestore
        .collection("Posts")
        .where('uid', isEqualTo: uid)
        .get();

    for (var post in userPosts.docs) {
      deleteBatch.delete(post.reference);
    }

    QuerySnapshot userComments = await firestore
        .collection("Comments")
        .where('uid', isEqualTo: uid)
        .get();

    for (var comment in userComments.docs) {
      deleteBatch.delete(comment.reference);
    }

    await deleteBatch.commit();

    WriteBatch updateBatch = firestore.batch();

    QuerySnapshot allPosts = await firestore.collection('Posts').get();
    for (QueryDocumentSnapshot post in allPosts.docs) {
      Map<String, dynamic> postData = post.data() as Map<String, dynamic>;
      var likedBy = postData['likedBy'] as List<dynamic>? ?? [];

      if (likedBy.contains(uid)) {
        if (postData.containsKey('likes') && postData['likes'] is int) {
          updateBatch.update(post.reference, {
            'likedBy': FieldValue.arrayRemove([uid]),
            'likes': FieldValue.increment(-1),
          });
        } else {
          updateBatch.update(post.reference, {
            'likedBy': FieldValue.arrayRemove([uid]),
          });
        }
      }
    }

    await updateBatch.commit();
  }

  @override
  Future<void> followUser(String uid) async {
    final currentUserId = _auth.currentUser!.uid;
    await firebaseFirestore
        .collection('users')
        .doc(currentUserId)
        .collection("Following")
        .doc(uid)
        .set({});
    await firebaseFirestore
        .collection('users')
        .doc(uid)
        .collection("Followers")
        .doc(currentUserId)
        .set({});
  }

  @override
  Future<void> unFollowUser(String uid) async {
    final currentUserId = _auth.currentUser!.uid;
    await firebaseFirestore
        .collection('users')
        .doc(currentUserId)
        .collection("Following")
        .doc(uid)
        .delete();
    await firebaseFirestore
        .collection('users')
        .doc(uid)
        .collection("Followers")
        .doc(currentUserId)
        .delete();
  }

  @override
  Future<List<String>> getFollowerUids(String uid) async {
    final snapshot = await firebaseFirestore
        .collection('users')
        .doc(uid)
        .collection('Followers')
        .get();
    return snapshot.docs.map((doc) => doc.id).toList();
  }

  @override
  Future<List<String>> getFollowingUids(String uid) async {
    final snapshot = await firebaseFirestore
        .collection('users')
        .doc(uid)
        .collection('Following')
        .get();
    return snapshot.docs.map((doc) => doc.id).toList();
  }

  Future<List<ProfileUser>> searchUsers(String searchTerm) async {
    try {
      QuerySnapshot snapshot = await firebaseFirestore
          .collection('users')
          .where('email', isGreaterThanOrEqualTo: searchTerm)
          .where('email', isLessThanOrEqualTo: '$searchTerm\uf8ff')
          .get();
      return snapshot.docs
          .map((doc) => ProfileUser.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }
}
