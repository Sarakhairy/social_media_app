import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_media_app/features/home/domain/entities/post.dart';
import 'package:social_media_app/features/home/domain/repos/home_repo.dart';
import 'package:social_media_app/features/home/presentation/pages/home_page.dart';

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
  
  
}
