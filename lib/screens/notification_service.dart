import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

class NotificationService {
  static Future<void> sendMeetingNotification() async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    await firestore.collection('notifications').add({
      'title': 'Meeting Reminder',
      'body': 'Meeting tomorrow',
      'timestamp': FieldValue.serverTimestamp(),
    });
    QuerySnapshot usersSnapshot = await firestore.collection('users').get();
    const serverKey = 'YOUR_FIREBASE_SERVER_KEY';
    for (var doc in usersSnapshot.docs) {
      if (doc['fcmToken'] != null) {
        final fcmToken = doc['fcmToken'];
        await http.post(
          Uri.parse('https://fcm.googleapis.com/fcm/send'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'key=$serverKey',
          },
          body: jsonEncode({
            'to': fcmToken,
            'notification': {
              'title': 'Meeting Reminder',
              'body': 'Meeting tomorrow',
            },
            'data': {'click_action': 'FLUTTER_NOTIFICATION_CLICK'},
          }),
        );
      }
    }
  }
}
