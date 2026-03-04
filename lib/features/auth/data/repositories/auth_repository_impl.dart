import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  AuthRepositoryImpl(this._auth, this._firestore);

  @override
  Future<Either<Failure, UserEntity>> signup(
    String name,
    String email,
    String password,
    UserRole role,
  ) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        return Left(AuthFailure('Signup failed: User is null'));
      }

      final uid = credential.user!.uid;
      final userData = {
        'name': name,
        'email': email,
        'role': role.name, // 'admin' or 'staff'
      };

      await _firestore.collection('users').doc(uid).set(userData);

      return Right(UserEntity(uid: uid, name: name, email: email, role: role));
    } on FirebaseAuthException catch (e) {
      logger.e('Signup Error: ${e.message}');
      return Left(AuthFailure(e.message ?? 'Signup error'));
    } catch (e) {
      logger.e('Error: $e');
      return Left(AuthFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> login(
    String email,
    String password,
  ) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user == null) {
        return Left(AuthFailure('Login failed: User is null'));
      }

      final userData = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (!userData.exists) {
        return Left(AuthFailure('User data not found in Firestore'));
      }

      return Right(
        UserEntity.fromJson({
          'uid': userCredential.user!.uid,
          ...userData.data()!,
        }),
      );
    } on FirebaseAuthException catch (e) {
      logger.e('Auth Error: ${e.message}');
      return Left(AuthFailure(e.message ?? 'Authentication error'));
    } catch (e) {
      logger.e('Error: $e');
      return Left(AuthFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<void> logout() async {
    await _auth.signOut();
  }

  @override
  Stream<UserEntity?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;

      // Retry up to 5 times (500 ms apart) to handle the race condition where
      // the Firestore user doc hasn't been written yet (e.g. first Google sign-in).
      DocumentSnapshot<Map<String, dynamic>> doc;
      for (int i = 0; i < 5; i++) {
        doc = await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists) {
          return UserEntity.fromJson({'uid': user.uid, ...doc.data()!});
        }
        await Future.delayed(const Duration(milliseconds: 500));
      }

      // Firestore doc still missing – return null so router keeps user on login.
      return null;
    });
  }

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return Left(AuthFailure('No user logged in'));

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (!doc.exists) return Left(AuthFailure('User data not found'));

      return Right(UserEntity.fromJson({'uid': user.uid, ...doc.data()!}));
    } catch (e) {
      return Left(AuthFailure('Failed to fetch user data'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return Left(AuthFailure('Google sign-in was cancelled'));
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      if (userCredential.user == null) {
        return Left(AuthFailure('Google sign-in failed: user is null'));
      }

      final uid = userCredential.user!.uid;
      final docRef = _firestore.collection('users').doc(uid);
      final doc = await docRef.get();

      UserRole role = UserRole.staff;
      String name = googleUser.displayName ?? googleUser.email.split('@').first;
      String email = googleUser.email;

      if (!doc.exists) {
        // First-time Google sign-in → create Firestore record
        await docRef.set({'name': name, 'email': email, 'role': role.name});
      } else {
        // Existing user → read role from Firestore
        final data = doc.data()!;
        role = UserRole.values.firstWhere(
          (r) => r.name == (data['role'] as String?),
          orElse: () => UserRole.staff,
        );
        name = data['name'] as String? ?? name;
      }

      return Right(UserEntity(uid: uid, name: name, email: email, role: role));
    } on FirebaseAuthException catch (e) {
      logger.e('Google Auth Error: ${e.message}');
      return Left(AuthFailure(e.message ?? 'Google authentication error'));
    } catch (e) {
      logger.e('Google Sign-In Error: $e');
      return Left(AuthFailure('Google sign-in failed'));
    }
  }
}
