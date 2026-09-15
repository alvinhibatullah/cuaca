import 'package:firebase_auth/firebase_auth.dart';
import '../../data/datasources/firebase_auth_datasource.dart';

class LinkWithGoogle {
  final FirebaseAuthDataSource dataSource;

  LinkWithGoogle(this.dataSource);

  Future<UserCredential?> call() {
    return dataSource.linkWithGoogle();
  }
}
