import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:ai_meeting_app/core/network/api_client.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final Dio _dio = ApiClient.instance.dio;

  Future<UserCredential?> signInWithGoogle() async {
    UserCredential userCredential;

    if (kIsWeb) {
      // On Web, Firebase popup is the standard and reliable Google Sign-In flow
      userCredential = await _firebaseAuth.signInWithPopup(GoogleAuthProvider());
    } else if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      try {
        final GoogleSignInAccount googleUser =
            await GoogleSignIn.instance.authenticate();
        final GoogleSignInAuthentication googleAuth = googleUser.authentication;

        if (googleAuth.idToken == null) {
          throw Exception(
            'Google Sign-In did not return an ID token. Check SHA-1 fingerprint in Firebase Console.',
          );
        }

        final AuthCredential credential = GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
        );

        userCredential = await _firebaseAuth.signInWithCredential(credential);
      } on GoogleSignInException catch (e) {
        if (e.code == GoogleSignInExceptionCode.canceled) {
          return null;
        }
        throw Exception(
          'Google Sign-In failed (${e.code.name}): ${e.description ?? 'Check Google Play Services & Firebase SHA-1'}',
        );
      }
    } else {
      throw Exception(
        'Google Sign-In is supported on Android, iOS, and Web. Please use Email & Password on Windows desktop.',
      );
    }

    final User? user = userCredential.user;
    if (user == null) {
      throw Exception('User not found after Google Sign-In');
    }

    final String? idToken = await user.getIdToken();
    if (idToken == null) {
      throw Exception('Firebase ID token not available');
    }

    await _dio.post(
      '/api/auth/login',
      data: {},
      options: Options(headers: {'Authorization': 'Bearer $idToken'}),
    );

    return userCredential;
  }

  Future<UserCredential?> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final UserCredential userCredential =
        await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final User? user = userCredential.user;
    if (user == null) {
      throw Exception('Firebase user not found');
    }

    await user.updateDisplayName(name.trim());
    final String? idToken = await user.getIdToken(true);
    if (idToken == null) {
      throw Exception('Firebase ID token not available');
    }

    await _dio.post(
      '/api/auth/register',
      data: {'name': name.trim()},
      options: Options(headers: {'Authorization': 'Bearer $idToken'}),
    );

    return userCredential;
  }

  Future<UserCredential?> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final UserCredential userCredential =
        await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = userCredential.user;
    if (user == null) return null;

    final idToken = await user.getIdToken();
    if (idToken == null) return null;

    final response = await _dio.post(
      '/api/auth/login',
      data: {},
      options: Options(headers: {'Authorization': 'Bearer $idToken'}),
    );

    if (response.data['success'] == true) {
      return userCredential;
    }
    return null;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    await _firebaseAuth.signOut();
  }
}
