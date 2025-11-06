// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';

// class LoginPage extends StatefulWidget {
//   const LoginPage({super.key});
//   @override
//   State<LoginPage> createState() => _LoginPageState();
// }

// class _LoginPageState extends State<LoginPage> {
//   final emailPhoneController = TextEditingController();
//   final passwordController = TextEditingController();
//   FirebaseAuth auth = FirebaseAuth.instance;
//   FirebaseFirestore firestore = FirebaseFirestore.instance;

//   void login() async {
//     final emailOrPhone = emailPhoneController.text;
//     final password = passwordController.text;
//     try {
//       QuerySnapshot query = await firestore
//           .collection('users')
//           .where('email', isEqualTo: emailOrPhone)
//           .get();
//       if (query.docs.isEmpty)
//         query = await firestore
//             .collection('users')
//             .where('phone', isEqualTo: emailOrPhone)
//             .get();
//       if (query.docs.isNotEmpty) {
//         String email = query.docs.first['email'];
//         await auth.signInWithEmailAndPassword(email: email, password: password);
//         Navigator.pushReplacementNamed(context, '/main');
//         Fluttertoast.showToast(msg: "Login Successful");
//       } else
//         Fluttertoast.showToast(msg: "User not found");
//     } on FirebaseAuthException catch (e) {
//       Fluttertoast.showToast(msg: e.message!);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Login")),
//       body: Padding(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           children: [
//             TextField(
//               controller: emailPhoneController,
//               decoration: InputDecoration(labelText: "Email or Phone"),
//             ),
//             TextField(
//               controller: passwordController,
//               obscureText: true,
//               decoration: InputDecoration(labelText: "Password"),
//             ),
//             SizedBox(height: 20),
//             ElevatedButton(onPressed: login, child: Text("Login")),
//             ElevatedButton(
//               onPressed: () => Navigator.pushNamed(context, '/register'),
//               child: Text("Register"),
//             ),
//             ElevatedButton(
//               onPressed: () => Navigator.pushNamed(context, '/otp-login'),
//               child: Text("Login with OTP"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:attendenceapp/db/database_helper.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'main_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailPhoneController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void login() async {
    if (_formKey.currentState!.validate()) {
      final user = await DatabaseHelper.instance.loginUser(
        emailPhoneController.text.trim(),
        passwordController.text,
      );
      if (user != null) {
        Fluttertoast.showToast(msg: "Login successful");
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => MainPage(user: user)),
        );
      } else {
        Fluttertoast.showToast(msg: "Invalid email/phone or password");
      }
    }
  }

  String? validateEmailOrPhone(String? value) {
    if (value == null || value.isEmpty) return "Enter email or phone";
    final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");
    final phoneRegex = RegExp(r'^\d{10,15}$');
    if (!emailRegex.hasMatch(value) && !phoneRegex.hasMatch(value)) {
      return "Enter valid email or phone";
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return "Enter password";
    if (value.length < 6) return "Password must be at least 6 characters";
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Text(
                "Welcome Back",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              TextFormField(
                controller: emailPhoneController,
                decoration: const InputDecoration(
                  labelText: "Email or Phone",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: validateEmailOrPhone,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                validator: validatePassword,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: login,
                  child: const Text("Login", style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterPage()),
                ),
                child: const Text(
                  "Don't have an account? Register",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
