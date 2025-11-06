import 'package:attendenceapp/db/database_helper.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class StaffPage extends StatefulWidget {
  const StaffPage({super.key});
  @override
  State<StaffPage> createState() => _StaffPageState();
}

class _StaffPageState extends State<StaffPage> {
  List<Map<String, dynamic>> userList = [];
  List<Map<String, dynamic>> staffList = [];
  final positionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    final users = await DatabaseHelper.instance.getAllUsers();
    final staff = await DatabaseHelper.instance.getAllStaff();
    setState(() {
      userList = users;
      staffList = staff;
    });
  }

  Map<String, dynamic>? getStaffByUserId(int userId) {
    try {
      return staffList.firstWhere((s) => s['userId'] == userId);
    } catch (_) {
      return null;
    }
  }

  void togglePresent(int staffId, int currentStatus) async {
    await DatabaseHelper.instance.updateStaff(staffId, {
      'present': currentStatus == 1 ? 0 : 1,
    });
    loadData();
  }

  void deleteStaff(int staffId) async {
    await DatabaseHelper.instance.deleteStaff(staffId);
    loadData();
  }

  void editPosition(int staffId, String currentPosition) async {
    positionController.text = currentPosition;
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text("Edit Position"),
          content: TextField(
            controller: positionController,
            decoration: InputDecoration(labelText: "Position"),
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                await DatabaseHelper.instance.updateStaff(staffId, {
                  'position': positionController.text,
                });
                positionController.clear();
                Navigator.pop(context);
                loadData();
              },
              child: Text("Save"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
          ],
        );
      },
    );
  }

  Widget buildUserCard(Map<String, dynamic> user) {
    final staff = getStaffByUserId(user['id']);
    final isStaff = staff != null;
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 3,
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          user['name'],
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text("Email: ${user['email']}"),
            Text("Phone: ${user['phone']}"),
            Text("Address: ${user['address']}"),
            if (isStaff) Text("Position: ${staff['position']}"),
          ],
        ),
        leading: isStaff
            ? IconButton(
                icon: Icon(
                  staff['present'] == 1
                      ? Icons.check_circle
                      : Icons.circle_outlined,
                  color: staff['present'] == 1 ? Colors.green : Colors.grey,
                ),
                onPressed: () =>
                    togglePresent(staff['staffId'], staff['present']),
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isStaff)
              IconButton(
                icon: Icon(Icons.edit, color: Colors.orange),
                onPressed: () =>
                    editPosition(staff['staffId'], staff['position']),
              ),
            if (isStaff)
              IconButton(
                icon: Icon(Icons.delete, color: Colors.red),
                onPressed: () => deleteStaff(staff['staffId']),
              ),
          ],
        ),
      ),
    );
  }

  void registerNewStaff() {
    // Open a bottom sheet to add a new user and staff
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final addressController = TextEditingController();
    final passwordController = TextEditingController();
    final positionController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Text(
                  "Register New Staff",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: "Name"),
                ),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(labelText: "Email"),
                ),
                TextField(
                  controller: phoneController,
                  decoration: InputDecoration(labelText: "Phone"),
                ),
                TextField(
                  controller: addressController,
                  decoration: InputDecoration(labelText: "Address"),
                ),
                TextField(
                  controller: passwordController,
                  decoration: InputDecoration(labelText: "Password"),
                  obscureText: true,
                ),
                TextField(
                  controller: positionController,
                  decoration: InputDecoration(labelText: "Position"),
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.isEmpty ||
                        emailController.text.isEmpty ||
                        phoneController.text.isEmpty ||
                        addressController.text.isEmpty ||
                        passwordController.text.isEmpty ||
                        positionController.text.isEmpty) {
                      Fluttertoast.showToast(msg: "Please fill all fields");
                      return;
                    }

                    // Register user
                    final userId = await DatabaseHelper.instance.registerUser({
                      'name': nameController.text,
                      'email': emailController.text,
                      'phone': phoneController.text,
                      'address': addressController.text,
                      'password': passwordController.text,
                    });

                    // Add staff entry
                    await DatabaseHelper.instance.addStaff({
                      'userId': userId,
                      'position': positionController.text,
                      'present': 0,
                    });

                    Navigator.pop(context);
                    loadData();
                    Fluttertoast.showToast(
                      msg: "Staff registered successfully",
                    );
                  },
                  child: Text("Register Staff"),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Staff Attendance")),
      body: userList.isEmpty
          ? Center(child: Text("No users registered yet"))
          : ListView.builder(
              itemCount: userList.length,
              itemBuilder: (context, index) {
                return buildUserCard(userList[index]);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: registerNewStaff,
        child: Icon(Icons.person_add),
      ),
    );
  }
}
