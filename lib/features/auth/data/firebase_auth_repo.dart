import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_media_app/features/auth/domain/entities/app_user.dart';
import 'package:social_media_app/features/auth/domain/repos/auth_repo.dart';

class FirebaseAuthRepo implements AuthRepo {
  FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  @override
  AppUser? getCurrentUser() {
    User? user = firebaseAuth.currentUser;
    if (user != null) {
      return AppUser(
          uid: user.uid, email: user.email ?? '', name: user.displayName ?? '');
    }
    return null;
  }

  @override
  Future<AppUser?> loginWithEmailAndPassword(String email, String password) async{
    try{
      UserCredential userCredential = await firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
      User? user = userCredential.user;
      if(user!=null){
        return AppUser(uid: user.uid, email: user.email??'', name: user.displayName??'');
      }
      return null;
    }catch(e){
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
  ) async{
    try{
      UserCredential userCredential = await firebaseAuth.createUserWithEmailAndPassword(email: email, password: password);
      User? user = userCredential.user;
      if(user!=null){
        await user.updateDisplayName(name);
        return AppUser(uid: user.uid, email: user.email??'', name: name);
      }
      return null;
    }catch(e){
      throw Exception('Registration failed: $e');
    }
  }
}
