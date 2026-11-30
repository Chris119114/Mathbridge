import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'lesson.dart';
import 'main.dart';

const adminEmail = 'mathbridge.gh@gmail.com';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final code = TextEditingController();
  final title = TextEditingController();
  final link = TextEditingController();
  String? token;
  bool codeSent = false;
  bool busy = false;
  String level = 'JHS';
  String topic = topics['JHS']!.first;
  String type = 'file';
  XFile? file;

  @override
  void dispose() {
    code.dispose();
    title.dispose();
    link.dispose();
    super.dispose();
  }

  void show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> run(Future<void> Function() task) async {
    setState(() => busy = true);
    try {
      await task();
    } catch (e) {
      show('Failed: $e');
    }
    if (mounted) setState(() => busy = false);
  }

  Future<String> send(String path, Object body,
      [String contentType = 'application/json']) async {
    final response = await http
        .post(Uri.https(supabaseHost, path),
            headers: {
              'apikey': supabaseKey,
              'Content-Type': contentType,
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: body)
        .timeout(const Duration(minutes: 5));
    if (response.statusCode >= 300) {
      throw Exception(response.body);
    }
    return response.body;
  }

  Future<void> sendCode() => run(() async {
        await send('/auth/v1/otp',
            jsonEncode({'email': adminEmail, 'create_user': true}));
        codeSent = true;
        show('Code sent to the admin email');
      });

  Future<void> verify() => run(() async {
        final body = await send(
            '/auth/v1/verify',
            jsonEncode({
              'type': 'email',
              'email': adminEmail,
              'token': code.text.trim(),
            }));
        token = jsonDecode(body)['access_token'] as String;
      });

  Future<void> pickFile() async {
    final mime = type == 'file'
        ? 'application/pdf'
        : type == 'audio'
            ? 'audio/*'
            : 'video/*';
    final picked = await openFile(acceptedTypeGroups: [
      XTypeGroup(label: type, mimeTypes: [mime]),
    ]);
    if (picked != null && mounted) setState(() => file = picked);
  }

  Future<void> publish() => run(() async {
        if (title.text.trim().isEmpty) {
          show('Enter a title');
          return;
        }
        var url = link.text.trim();
        final chosen = file;
        if (chosen != null) {
          if (await chosen.length() > 50 * 1024 * 1024) {
            show('File is larger than 50 MB');
            return;
          }
          final safe =
              chosen.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
          final name = '${DateTime.now().millisecondsSinceEpoch}-$safe';
          final fallback = type == 'file'
              ? 'application/pdf'
              : type == 'audio'
                  ? 'audio/mpeg'
                  : 'video/mp4';
          await send('/storage/v1/object/materials/$name',
              await chosen.readAsBytes(), chosen.mimeType ?? fallback);
          url = 'https://$supabaseHost'
              '/storage/v1/object/public/materials/$name';
        } else if (type != 'video' || videoId(url) == null) {
          show('Choose a file or paste a YouTube video link');
          return;
        }
        await send(
            '/rest/v1/lessons',
            jsonEncode({
              'level': level,
              'topic': topic,
              'title': title.text.trim(),
              'type': type,
              'url': url,
            }));
        title.clear();
        link.clear();
        file = null;
        show('Published!');
      });

  Widget menu(String value, List<String> items,
      void Function(String) change) {
    return DropdownButton<String>(
      isExpanded: true,
      value: value,
      items: [
        for (final item in items)
          DropdownMenuItem(value: item, child: Text(item)),
      ],
      onChanged: busy ? null : (v) => setState(() => change(v!)),
    );
  }

  Widget button(String label, VoidCallback action) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: ElevatedButton(
        onPressed: busy ? null : action,
        child: Text(busy ? 'Please wait...' : label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (token == null) ...[
            const Text('Admin sign in: $adminEmail'),
            button(codeSent ? 'Resend code' : 'Send code', sendCode),
            if (codeSent) ...[
              TextField(
                controller: code,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Code'),
              ),
              button('Verify', verify),
            ],
          ] else ...[
            menu(level, topics.keys.toList(), (v) {
              level = v;
              topic = topics[v]!.first;
            }),
            menu(topic, topics[level]!, (v) => topic = v),
            menu(type, const ['file', 'audio', 'video'], (v) {
              type = v;
              file = null;
              link.clear();
            }),
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            if (type == 'video')
              TextField(
                controller: link,
                decoration: const InputDecoration(
                    labelText: 'YouTube link (or choose a file)'),
              ),
            button('Choose file', pickFile),
            if (file != null) ...[
              Text(file!.name),
              TextButton(
                onPressed: busy ? null : () => setState(() => file = null),
                child: const Text('Remove file'),
              ),
            ],
            button('Publish', publish),
          ],
        ],
      ),
    );
  }
}
// END
