// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'database_helper.dart';

// class MainPage extends StatelessWidget {
//   final Map<String, dynamic> user;
//   const MainPage({super.key, required this.user});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Welcome ${user['name']}"),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.notifications),
//             onPressed: () {
//               Navigator.push(context,
//                   MaterialPageRoute(builder: (_) => NotificationsPage()));
//             },
//           ),
//           IconButton(
//             icon: Icon(Icons.group),
//             onPressed: () {
//               Navigator.push(context,
//                   MaterialPageRoute(builder: (_) => StaffPage()));
//             },
//           ),
//         ],
//       ),
//       body: Center(
//         child: Text(
//           "Email: ${user['email']}\nPhone: ${user['phone']}",
//           textAlign: TextAlign.center,
//         ),
//       ),
//     );
//   }
// }

// // ================== Notifications Page (Firebase Firestore) ==================
// class NotificationsPage extends StatelessWidget {
//   final FirebaseFirestore firestore = FirebaseFirestore.instance;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Notifications")),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: firestore
//             .collection('notifications')
//             .orderBy('timestamp', descending: true)
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData)
//             return Center(child: CircularProgressIndicator());
//           final notifications = snapshot.data!.docs;
//           if (notifications.isEmpty)
//             return Center(child: Text("No notifications yet"));
//           return ListView.builder(
//             itemCount: notifications.length,
//             itemBuilder: (context, index) {
//               final data = notifications[index];
//               return ListTile(
//                 title: Text(data['title'] ?? ''),
//                 subtitle: Text(data['body'] ?? ''),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }

// // ================== Staff Attendance Page (SQLite CRUD) ==================
// class StaffPage extends StatefulWidget {
//   @override
//   State<StaffPage> createState() => _StaffPageState();
// }

// class _StaffPageState extends State<StaffPage> {
//   List<Map<String, dynamic>> staffList = [];
//   final nameController = TextEditingController();
//   final positionController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     loadStaff();
//   }

//   void loadStaff() async {
//     final db = await DatabaseHelper.instance.database;
//     final data = await db.query('staff', orderBy: 'id DESC');
//     setState(() {
//       staffList = data.map((e) => Map<String, dynamic>.from(e)).toList();
//     });
//   }

//   void addStaff() async {
//     if (nameController.text.isEmpty || positionController.text.isEmpty) {
//       Fluttertoast.showToast(msg: "Enter name & position");
//       return;
//     }
//     final db = await DatabaseHelper.instance.database;
//     await db.insert('staff', {
//       'name': nameController.text,
//       'position': positionController.text,
//       'present': 0
//     });
//     nameController.clear();
//     positionController.clear();
//     loadStaff();
//   }

//   void togglePresent(int id, int currentStatus) async {
//     final db = await DatabaseHelper.instance.database;
//     await db.update('staff', {'present': currentStatus == 1 ? 0 : 1},
//         where: 'id = ?', whereArgs: [id]);
//     loadStaff();
//   }

//   void deleteStaff(int id) async {
//     final db = await DatabaseHelper.instance.database;
//     await db.delete('staff', where: 'id = ?', whereArgs: [id]);
//     loadStaff();
//   }

//   void editStaff(int id, String name, String position) async {
//     nameController.text = name;
//     positionController.text = position;
//     showDialog(
//         context: context,
//         builder: (_) {
//           return AlertDialog(
//             title: Text("Edit Staff"),
//             content: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(controller: nameController, decoration: InputDecoration(labelText: "Name")),
//                 TextField(controller: positionController, decoration: InputDecoration(labelText: "Position")),
//               ],
//             ),
//             actions: [
//               ElevatedButton(
//                   onPressed: () async {
//                     final db = await DatabaseHelper.instance.database;
//                     await db.update(
//                         'staff',
//                         {'name': nameController.text, 'position': positionController.text},
//                         where: 'id = ?',
//                         whereArgs: [id]);
//                     nameController.clear();
//                     positionController.clear();
//                     Navigator.pop(context);
//                     loadStaff();
//                   },
//                   child: Text("Save")),
//               ElevatedButton(onPressed: () { Navigator.pop(context); }, child: Text("Cancel"))
//             ],
//           );
//         });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         appBar: AppBar(title: Text("Staff Attendance")),
//         body: Column(
//           children: [
//             Padding(
//               padding: EdgeInsets.all(16),
//               child: Column(
//                 children: [
//                   TextField(controller: nameController, decoration: InputDecoration(labelText: "Name")),
//                   TextField(controller: positionController, decoration: InputDecoration(labelText: "Position")),
//                   SizedBox(height: 10),
//                   ElevatedButton(onPressed: addStaff, child: Text("Add Staff"))
//                 ],
//               ),
//             ),
//             Expanded(
//                 child: ListView.builder(
//                     itemCount: staffList.length,
//                     itemBuilder: (context, index) {
//                       final staff = staffList[index];
//                       return ListTile(
//                         title: Text(staff['name']),
//                         subtitle: Text(staff['position']),
//                         leading: IconButton(
//                           icon: Icon(
//                             staff['present'] == 1 ? Icons.check_circle : Icons.circle_outlined,
//                             color: staff['present'] == 1 ? Colors.green : Colors.grey,
//                           ),
//                           onPressed: () { togglePresent(staff['id'], staff['present']); },
//                         ),
//                         trailing: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             IconButton(
//                                 icon: Icon(Icons.edit),
//                                 onPressed: () { editStaff(staff['id'], staff['name'], staff['position']); }),
//                             IconButton(
//                                 icon: Icon(Icons.delete),
//                                 onPressed: () { deleteStaff(staff['id']); }),
//                           ],
//                         ),
//                       );
//                     }))
//           ],
//         ));
//   }
// }

// import 'package:flutter/material.dart';

// class MainPage extends StatelessWidget {
//   final Map<String, dynamic> user;
//   const MainPage({super.key, required this.user});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Welcome ${user['name']}")),
//       body: Center(
//         child: Text(
//           "Email: ${user['email']}\nPhone: ${user['phone']}",
//           textAlign: TextAlign.center,
//         ),
//       ),
//     );
//   }
// }

import 'package:attendenceapp/screens/notification_page.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'login_page.dart';
import 'staff_page.dart';

class MainPage extends StatelessWidget {
  final Map<String, dynamic> user;
  const MainPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome ${user['name']}"),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => NotificationsPage()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.group),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => StaffPage()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              Fluttertoast.showToast(msg: "Logged out successfully");
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => LoginPage()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Text(
          "Email: ${user['email']}\nPhone: ${user['phone']}",
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
