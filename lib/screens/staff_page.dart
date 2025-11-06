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
  int presentCount = 0;
  int absentCount = 0;

  final positionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final users = await DatabaseHelper.instance.getAllUsers();
    final staff = await DatabaseHelper.instance.getAllStaff();

    int pCount = 0;
    int aCount = 0;
    for (var s in staff) {
      if (s['present'] == 1) {
        pCount++;
      } else {
        aCount++;
      }
    }

    setState(() {
      userList = users;
      staffList = staff;
      presentCount = pCount;
      absentCount = aCount;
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
    Fluttertoast.showToast(msg: "Staff deleted");
    loadData();
  }

  void editPosition(int staffId, String currentPosition) async {
    positionController.text = currentPosition;
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Edit Position"),
          content: TextField(
            controller: positionController,
            decoration: const InputDecoration(labelText: "Position"),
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
              child: const Text("Save"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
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
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          title: Text(
            user['name'],
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Email: ${user['email']}"),
              Text("Phone: ${user['phone']}"),
              Text("Address: ${user['address']}"),
              if (isStaff)
                Text(
                  "Position: ${staff['position']}",
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
            ],
          ),
          leading: isStaff
              ? IconButton(
                  icon: Icon(
                    staff['present'] == 1
                        ? Icons.check_circle
                        : Icons.circle_outlined,
                    color: staff['present'] == 1
                        ? Colors.green
                        : Colors.grey[400],
                  ),
                  onPressed: () =>
                      togglePresent(staff['staffId'], staff['present']),
                )
              : const Icon(Icons.person_outline, color: Colors.grey),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isStaff)
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.orange),
                  onPressed: () =>
                      editPosition(staff['staffId'], staff['position']),
                ),
              if (isStaff)
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => deleteStaff(staff['staffId']),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void registerNewStaff() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final addressController = TextEditingController();
    final passwordController = TextEditingController();
    final positionController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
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
                const Text(
                  "Register New Staff",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Name"),
                ),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: "Email"),
                ),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: "Phone"),
                ),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: "Address"),
                ),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: "Password"),
                ),
                TextField(
                  controller: positionController,
                  decoration: const InputDecoration(labelText: "Position"),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.person_add),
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
                  label: const Text("Register Staff"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final deviceHeight = MediaQuery.of(context).size.height;
    final deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Staff Attendance"),
        backgroundColor: Colors.blue,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Attendance summary
          Container(
            width: deviceWidth,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            color: Colors.blue[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  "Present: $presentCount",
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "Absent: $absentCount",
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // User list
          Expanded(
            child: userList.isEmpty
                ? const Center(child: Text("No users registered yet"))
                : ListView.builder(
                    itemCount: userList.length,
                    itemBuilder: (context, index) {
                      return buildUserCard(userList[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: registerNewStaff,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.person_add_alt_1),
      ),
    );
  }
}
