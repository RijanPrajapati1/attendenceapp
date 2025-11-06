import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class OTPLoginPage extends StatefulWidget {
  const OTPLoginPage({super.key});
  @override
  State<OTPLoginPage> createState() => _OTPLoginPageState();
}

class _OTPLoginPageState extends State<OTPLoginPage> {
  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  FirebaseAuth auth = FirebaseAuth.instance;
  String verificationIdReceived = '';

  void sendOTP() async {
    await auth.verifyPhoneNumber(
      phoneNumber: phoneController.text,
      verificationCompleted: (PhoneAuthCredential credential) async {
        await auth.signInWithCredential(credential);
        Fluttertoast.showToast(msg: "Login Successful");
        Navigator.pushReplacementNamed(context, '/main');
      },
      verificationFailed: (FirebaseAuthException e) {
        Fluttertoast.showToast(msg: e.message!);
      },
      codeSent: (String verificationId, int? resendToken) {
        setState(() {
          verificationIdReceived = verificationId;
        });
        Fluttertoast.showToast(msg: "OTP Sent");
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  void verifyOTP() async {
    PhoneAuthCredential credential = PhoneAuthProvider.credential(
      verificationId: verificationIdReceived,
      smsCode: otpController.text,
    );
    try {
      await auth.signInWithCredential(credential);
      Fluttertoast.showToast(msg: "Login Successful");
      Navigator.pushReplacementNamed(context, '/main');
    } catch (e) {
      Fluttertoast.showToast(msg: "Invalid OTP");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("OTP Login")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: phoneController,
              decoration: InputDecoration(labelText: "Phone Number"),
            ),
            ElevatedButton(onPressed: sendOTP, child: Text("Send OTP")),
            TextField(
              controller: otpController,
              decoration: InputDecoration(labelText: "Enter OTP"),
            ),
            ElevatedButton(onPressed: verifyOTP, child: Text("Verify OTP")),
          ],
        ),
      ),
    );
  }
}
