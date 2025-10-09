import 'package:cloud_firestore/cloud_firestore.dart';

class Post {
  final String id;
  final String uid;
  final String name;
  final String email;
  final String message;
  final Timestamp timestamp;
  final int likCount;
  final List<String> likedBy;
  Post({
    required this.id,
    required this.uid,
    required this.name,
    required this.email,
    required this.message,
    required this.timestamp,
    required this.likCount,
    required this.likedBy,
  });
  factory Post.fromDocument(DocumentSnapshot doc) {
    return Post(
      id: doc.id,
      uid: doc['uid'],
      name: doc['name'],
      email: doc['email'],
      message: doc['message'],
      timestamp: doc['timestamp'],
      likCount: doc['likes']?? 0,
      likedBy: List<String>.from(doc['likedBy'] ?? []),
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'message': message,
      'timestamp': timestamp,
      'likes': likCount,
      'likedBy': likedBy,
    };
  }
}
