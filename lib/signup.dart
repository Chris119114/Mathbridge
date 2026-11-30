import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'lesson.dart';
import 'main.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final code = TextEditingController();
  bool codeSent = false;
  bool busy = false;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    code.dispose();
    super.dispose();
  }

  void show(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> post(String path, Map<String, dynamic> body) async {
    setState(() {
      busy = true;
    });
    try {
      final response = await http
          .post(
            Uri.https(supabaseHost, path),
            headers: {
              'apikey': supabaseKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) return true;
      final data = jsonDecode(response.body);
      if (mounted) show('${data['msg'] ?? 'Something went wrong'}');
    } catch (_) {
      if (mounted) show('Check your internet and try again');
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
    return false;
  }

  Future<void> sendCode() async {
    if (name.text.trim().isEmpty || !email.text.contains('@')) {
      show('Enter your name and a valid email');
      return;
    }
    final ok = await post('/auth/v1/otp', {
      'email': email.text.trim(),
      'create_user': true,
      'data': {'name': name.text.trim()},
    });
    if (ok && mounted) {
      setState(() {
        codeSent = true;
      });
      show('Code sent. Check your email and spam folder');
    }
  }

  Future<void> verify() async {
    final ok = await post('/auth/v1/verify', {
      'type': 'email',
      'email': email.text.trim(),
      'token': code.text.trim(),
    });
    if (!ok) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('signed_up', true);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign up')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (!codeSent) ...[
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Your name'),
            ),
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ] else ...[
            Text('Enter the code sent to ${email.text.trim()}'),
            TextField(
              controller: code,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Code'),
            ),
          ],
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: busy ? null : (codeSent ? verify : sendCode),
            child: Text(busy
                ? 'Please wait...'
                : codeSent
                    ? 'Verify'
                    : 'Send code'),
          ),
          if (codeSent)
            TextButton(
              onPressed: busy
                  ? null
                  : () {
                      setState(() {
                        codeSent = false;
                        code.clear();
                      });
                    },
              child: const Text('Change email or resend'),
            ),
        ],
      ),
    );
  }
}
