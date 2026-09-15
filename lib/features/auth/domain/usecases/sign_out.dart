import '../../data/datasources/firebase_auth_datasource.dart';

class SignOut {
  final FirebaseAuthDataSource dataSource;

  SignOut(this.dataSource);

  Future<void> call() {
    return dataSource.signOut();
  }
}
