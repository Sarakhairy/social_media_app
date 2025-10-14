import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_media_app/features/auth/domain/entities/app_user.dart';
import 'package:social_media_app/features/auth/domain/repos/auth_repo.dart';
import 'package:social_media_app/features/home/data/firebase_home_repo.dart';

class FirebaseAuthRepo implements AuthRepo {
  FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
  @override
  AppUser? getCurrentUser() {
    User? user = firebaseAuth.currentUser;
    if (user != null) {
      return AppUser(
        uid: user.uid,
        email: user.email ?? '',
        name: user.displayName ?? '',
      );
    }
    return null;
  }

  @override
  Future<AppUser?> loginWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      UserCredential userCredential = await firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password);
      User? user = userCredential.user;
      if (user != null) {
        return AppUser(
          uid: user.uid,
          email: user.email ?? '',
          name: user.displayName ?? '',
        );
      }
      return null;
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  @override
  Future<void> logout() {
    return firebaseAuth.signOut();
  }

  @override
  Future<AppUser?> registerWithEmailAndPassword(
    String email,
    String password,
    String name,
  ) async {
    try {
      await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      UserCredential loginCredential = await firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password);

      User? user = loginCredential.user;

      if (user != null) {
        await user.updateDisplayName(name);

        AppUser appUser = AppUser(
          uid: user.uid,
          email: user.email ?? '',
          name: name,
        );

        // حفظ البيانات في Firestore
        await firebaseFirestore
            .collection('users')
            .doc(appUser.uid)
            .set(appUser.toJson());

        return appUser;
      }

      return null;
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  @override
  Future<void> deleteAccount(String password) async {
  User? user = firebaseAuth.currentUser;

  if (user != null && user.email != null) {
    try {
      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);


      await FirebaseHomeRepo().deleteUser(user.uid);
      await user.delete();

      print("✅ Account deleted successfully.");
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        print("⚠️ Please log in again before deleting your account.");
      } else if (e.code == 'wrong-password') {
        print("❌ Wrong password. Could not reauthenticate user.");
      } else {
        print("❌ FirebaseAuth error: ${e.message}");
      }
    } catch (e) {
      print("❌ Unexpected error: $e");
    }
  } else {
    print("⚠️ No user is currently logged in.");
  }
}
}
