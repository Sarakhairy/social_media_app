import 'package:cloud_firestore/cloud_firestore.dart';

class Comment {
  final String id;
  final String postId;
  final String uid;
  final String email;
  final String name;
  final String message;
  final Timestamp timestamp;
  Comment({
    required this.id,
    required this.postId,
    required this.uid,
    required this.name,
    required this.email,
    required this.message,
    required this.timestamp,
  });
  factory Comment.fromDomcument(DocumentSnapshot doc) {
    return Comment(
      id: doc.id,
      postId: doc['postId'],
      uid: doc['uid'],
      name: doc['name'],
      email: doc['email'],
      message: doc['message'],
      timestamp: doc['timestamp'],
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'uid': uid,
      'name': name,
      'email': email,
      'message': message,
      'timestamp': timestamp,
    };
  }
}
