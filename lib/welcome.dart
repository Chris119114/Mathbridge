import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'admin.dart';
import 'main.dart';
import 'signup.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> start(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final signedUp = prefs.getBool('signed_up') ?? false;
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            signedUp ? const HomeScreen() : const SignupScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF303F9F),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                const Text('π',
                    style: TextStyle(fontSize: 120, color: Colors.white)),
                const Text('Welcome to MathBridge',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                const SizedBox(height: 16),
                const Text(
                    'Maths videos and lessons for JHS, SHS '
                    'and university learners.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: Colors.white70)),
                const SizedBox(height: 48),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC107),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 48, vertical: 16),
                  ),
                  onPressed: () => start(context),
                  child: const Text('Get Started',
                      style: TextStyle(fontSize: 18)),
                ),
                const SizedBox(height: 24),
                TextButton(
                  onP
