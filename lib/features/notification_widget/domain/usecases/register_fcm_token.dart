import '../../data/datasources/fcm_token_datasource.dart';

class RegisterFCMToken {
  final FCMTokenDataSource dataSource;
  RegisterFCMToken(this.dataSource);

  Future<void> call(String userId) {
    return dataSource.registerFCMToken(userId);
  }
}
