import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final titleController = TextEditingController();
  final bodyController = TextEditingController();

  void sendNotification() async {
    if (titleController.text.isEmpty || bodyController.text.isEmpty) {
      Fluttertoast.showToast(msg: "Enter title and body");
      return;
    }
    await firestore.collection('notifications').add({
      'title': titleController.text,
      'body': bodyController.text,
      'timestamp': FieldValue.serverTimestamp(),
    });
    titleController.clear();
    bodyController.clear();
    Fluttertoast.showToast(msg: "Notification sent");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Notifications")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(labelText: "Title"),
                ),
                TextField(
                  controller: bodyController,
                  decoration: InputDecoration(labelText: "Body"),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  onPressed: sendNotification,
                  child: Text("Send Notification"),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: firestore
                  .collection('notifications')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return Center(child: CircularProgressIndicator());
                final notifications = snapshot.data!.docs;
                if (notifications.isEmpty)
                  return Center(child: Text("No notifications yet"));
                return ListView.builder(
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final data = notifications[index];
                    return ListTile(
                      title: Text(data['title'] ?? ''),
                      subtitle: Text(data['body'] ?? ''),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
