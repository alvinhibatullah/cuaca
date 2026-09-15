import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/firebase/firebase_bootstrap.dart';
import '../../data/datasources/firebase_auth_datasource.dart';

final firebaseAuthDataSourceProvider = Provider<FirebaseAuthDataSource>((ref) {
  return FirebaseAuthDataSourceImpl();
});

final authStateChangesProvider = StreamProvider<User?>((ref) {
  // Tanpa Firebase tidak ada status auth untuk dipantau; kembalikan stream
  // berisi null alih-alih melempar dan mematikan layar yang memantaunya.
  if (!FirebaseBootstrap.isReady) return Stream<User?>.value(null);
  return ref.watch(firebaseAuthDataSourceProvider).authStateChanges;
});

class AuthController extends StateNotifier<AsyncValue<void>> {
  final FirebaseAuthDataSource dataSource;

  AuthController(this.dataSource) : super(const AsyncValue.data(null));

  Future<void> signInAnonymously() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await dataSource.signInAnonymously();
    });
  }

  Future<void> linkWithGoogle() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await dataSource.linkWithGoogle();
    });
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await dataSource.signOut();
    });
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController(ref.watch(firebaseAuthDataSourceProvider));
});
