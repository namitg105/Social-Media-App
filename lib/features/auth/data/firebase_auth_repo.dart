import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:instagram_app/features/auth/domain/entites/app_user.dart';
import 'package:instagram_app/features/auth/domain/repos/auth_repo.dart';

class FirebaseAuthRepo implements AuthRepo {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<AppUser?> loginWithEmailPassword(String email, String password) async {
    try {
      // Attempt sign in
      UserCredential userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Fetch user document from firestore
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      // Create app user
      AppUser user = AppUser(
        uid: userCredential.user!.uid,
        email: email,
        name: userDoc.exists ? (userDoc.data() as Map<String, dynamic>)['name'] : '',
      );

      return user;
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  @override
  Future<AppUser?> registerWithEmailPassword(
  String name,
  String email,
  String password,
) async {
  try {
    print("STEP 1");

    UserCredential userCredential =
        await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    print("STEP 2");

    AppUser user = AppUser(
      uid: userCredential.user!.uid,
      email: email,
      name: name,
    );

    print("STEP 3");

    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(user.toJson());

    print("STEP 4");

    return user;
  } catch (e) {
    print("REGISTER ERROR: $e");
    throw Exception('Registration failed: $e');
  }
}
  @override
  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    final firebaseUser = _firebaseAuth.currentUser;

    if (firebaseUser == null) {
      return null;
    }

    // Fetch user document from firestore to retrieve name field
    DocumentSnapshot userDoc = await _firestore.collection('users').doc(firebaseUser.uid).get();

    return AppUser(
      uid: firebaseUser.uid,
      email: firebaseUser.email!,
      name: userDoc.exists ? (userDoc.data() as Map<String, dynamic>)['name'] : '',
    );
  }
}