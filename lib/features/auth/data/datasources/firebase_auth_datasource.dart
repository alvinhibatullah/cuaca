import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/error/exceptions.dart';

abstract class FirebaseAuthDataSource {
  User? get currentUser;
  Stream<User?> get authStateChanges;
  Future<UserCredential> signInAnonymously();
  Future<UserCredential?> linkWithGoogle();
  Future<void> signOut();
}

class FirebaseAuthDataSourceImpl implements FirebaseAuthDataSource {
  final FirebaseAuth? _injectedAuth;
  final GoogleSignIn? _injectedGoogleSignIn;

  FirebaseAuthDataSourceImpl({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _injectedAuth = firebaseAuth,
        _injectedGoogleSignIn = googleSignIn;

  // Diselesaikan saat dipakai, bukan saat dibuat. `FirebaseAuth.instance`
  // melempar [core/no-app] bila init gagal, dan kalau itu terjadi di
  // konstruktor provider, seluruh pohon widget ikut gagal dibangun.
  FirebaseAuth get firebaseAuth => _injectedAuth ?? FirebaseAuth.instance;
  GoogleSignIn get googleSignIn => _injectedGoogleSignIn ?? GoogleSignIn();

  @override
  User? get currentUser => firebaseAuth.currentUser;

  @override
  Stream<User?> get authStateChanges => firebaseAuth.authStateChanges();

  @override
  Future<UserCredential> signInAnonymously() async {
    try {
      return await firebaseAuth.signInAnonymously();
    } catch (e) {
      throw AuthException(e.toString());
    }
  }

  @override
  Future<UserCredential?> linkWithGoogle() async {
    try {
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) return null; // Cancelled

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final user = firebaseAuth.currentUser;
      if (user != null && user.isAnonymous) {
        return await user.linkWithCredential(credential);
      } else {
        return await firebaseAuth.signInWithCredential(credential);
      }
    } catch (e) {
      throw AuthException('Gagal menghubungkan akun Google: ${e.toString()}');
    }
  }

  @override
  Future<void> signOut() async {
    await googleSignIn.signOut();
    await firebaseAuth.signOut();
  }
}
