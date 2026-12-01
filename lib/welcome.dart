import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'admin.dart';
import 'main.dart';
import 'signup.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> start(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final done = prefs.getBool('signed_up') ?? false;
    if (!context.mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => done ? const HomeScreen() : const SignupScreen()));
  }

  Widget words(String text, double size) => Padding(
      padding: const EdgeInsets.all(8),
      child: Text(text,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: size, color: Colors.white)));

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      words('π', 120),
      words('Welcome to MathBridge', 30),
      words('Maths lessons for JHS, SHS and university learners.', 18),
      const SizedBox(height: 40),
      ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFC107),
              foregroundColor: Colors.black),
          onPressed: () => start(context),
          child: const Text('Get Started')),
      TextButton(
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AdminScreen())),
          child: words('Admin', 14)),
    ];
    return Scaffold(
        backgroundColor: const Color(0xFF303F9F),
        body: Center(
            child: SingleChildScrollView(child: Column(children: items))));
  }
}
// END
