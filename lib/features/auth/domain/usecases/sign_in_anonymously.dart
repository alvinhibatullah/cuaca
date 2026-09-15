import 'package:firebase_auth/firebase_auth.dart';
import '../../data/datasources/firebase_auth_datasource.dart';

class SignInAnonymously {
  final FirebaseAuthDataSource dataSource;

  SignInAnonymously(this.dataSource);

  Future<UserCredential> call() {
    return dataSource.signInAnonymously();
  }
}
