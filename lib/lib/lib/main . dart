import 'package:flutter/material.dart';

void main() => runApp(const MathBridge());

class MathBridge extends StatelessWidget {
  const MathBridge({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MathBridge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const levels = ['JHS', 'SHS', 'University'];
    return Scaffold(
      appBar: AppBar(title: const Text('MathBridge')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Choose your level',
              style: TextStyle(fontSize: 22)),
          const SizedBox(height: 12),
          for (final level in levels)
            Card(
              child: ListTile(
                leading: const Icon(Icons.school),
                title: Text(level),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(
                        content: Text('$level lessons coming soon'))),
              ),
            ),
        ],
      ),
    );
  }
}
