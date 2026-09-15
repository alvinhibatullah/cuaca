import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FCMTokenDataSource {
  final FirebaseMessaging messaging;
  final FirebaseFirestore firestore;

  FCMTokenDataSource({
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
  })  : messaging = messaging ?? FirebaseMessaging.instance,
        firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> registerFCMToken(String userId) async {
    try {
      final notificationSettings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (notificationSettings.authorizationStatus == AuthorizationStatus.authorized) {
        final token = await messaging.getToken();
        if (token != null) {
          await firestore
              .collection('users')
              .doc(userId)
              .collection('fcmTokens')
              .doc(token)
              .set({
            'platform': 'flutter',
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }
    } catch (e) {
      // Ignored if permissions denied or offline
    }
  }
}
