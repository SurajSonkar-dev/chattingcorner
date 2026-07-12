import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../utils/constants.dart';

/// Background me message aaye to ye chalega (top-level hona zaroori hai).
@pragma('vm:entry-point')
Future<void> firebaseBgHandler(RemoteMessage message) async {
  // Background me system khud notification dikha deta hai.
}

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _local = FlutterLocalNotificationsPlugin();

  /// App start pe call karo (login ke baad).
  Future<void> init(String myUid) async {
    // Permission maango (iOS + Android 13+)
    await _fcm.requestPermission(alert: true, badge: true, sound: true);

    // Is device ka FCM token lo aur user doc me save karo
    final token = await _fcm.getToken();
    if (token != null) {
      await _db.collection(AppConstants.usersCollection).doc(myUid).update({
        'fcmToken': token,
      });
    }
    // Token refresh hone pe bhi update karo
    _fcm.onTokenRefresh.listen((t) {
      _db.collection(AppConstants.usersCollection).doc(myUid).update({
        'fcmToken': t,
      });
    });

    // Local notifications setup (app foreground me ho tab)
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _local.initialize(
      settings: const InitializationSettings(android: androidInit),
    );

    // App khula ho aur message aaye to manually dikhao
    FirebaseMessaging.onMessage.listen((message) {
      final n = message.notification;
      if (n != null) {
        _local.show(
          id: n.hashCode,
          title: n.title,
          body: n.body,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'chat_channel',
              'Chat Messages',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
        );
      }
    });
  }
}
