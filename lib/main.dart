import 'package:flutter/material.dart';
import 'lesson.dart';
import 'welcome.dart';

void main() => runApp(const MathBridge());

const topics = <String, List<String>>{
  'JHS': [
    'Numbers and Numeration', 'Basic Operations', 'Factors and Multiples',
    'Fractions', 'Decimals', 'Percentages', 'Integers',
    'Indices and Standard Form', 'Ratio and Proportion', 'Rates',
    'Sets', 'Number Patterns', 'Algebraic Expressions',
    'Linear Equations', 'Linear Inequalities', 'Relations and Mappings',
    'Coordinates and Graphs', 'Lines and Angles', 'Shapes and Solids',
    'Geometric Construction', 'Pythagoras Theorem',
    'Perimeter, Area and Volume', 'Measurement', 'Money and Finance',
    'Bearings and Vectors', 'Transformations and Enlargement',
    'Statistics', 'Probability',
  ],
  'SHS': [
    'Sets and Venn Diagrams', 'Real Number System', 'Number Bases',
    'Modular Arithmetic', 'Indices and Logarithms', 'Surds',
    'Algebraic Expressions', 'Linear Equations and Inequalities',
    'Simultaneous Equations', 'Quadratic Equations', 'Polynomials',
    'Relations and Functions', 'Variation', 'Percentages and Finance',
    'Sequences and Series', 'Binary Operations', 'Mathematical Logic',
    'Partial Fractions', 'Binomial Theorem', 'Matrices',
    'Coordinate Geometry', 'Plane Geometry', 'Circle Theorems',
    'Mensuration', 'Construction and Loci', 'Transformations',
    'Trigonometry', 'Bearings', 'Vectors', 'Differentiation',
    'Integration', 'Statistics', 'Permutations and Combinations',
    'Probability', 'Mechanics',
  ],
  'University': [
    'Logic, Sets and Proofs', 'Algebra and Trigonometry',
    'Calculus I', 'Calculus II', 'Multivariable Calculus',
    'Vector Calculus', 'Linear Algebra', 'Analytic Geometry',
    'Ordinary Differential Equations', 'Partial Differential Equations',
    'Probability', 'Statistics', 'Discrete Mathematics',
    'Number Theory', 'Abstract Algebra', 'Real Analysis',
    'Complex Analysis', 'Numerical Analysis', 'Topology',
    'Differential Geometry', 'Functional Analysis', 'Measure Theory',
    'Mathematical Methods', 'Mathematical Modelling',
    'Optimisation', 'Operations Research', 'Classical Mechanics',
    'Stochastic Processes', 'Financial Mathematics',
  ],
};

class MathBridge extends StatelessWidget {
  const MathBridge({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MathBridge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const WelcomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MathBridge')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Choose your level',
              style: TextStyle(fontSize: 22)),
          const SizedBox(height: 12),
          for (final level in topics.keys)
            Card(
              child: ListTile(
                leading: const Icon(Icons.school),
                title: Text(level),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TopicsScreen(level: level),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class TopicsScreen extends StatelessWidget {
  const TopicsScreen({super.key, required this.level});

  final String level;

  @override
  Widget build(BuildContext context) {
    final list = topics[level]!;
    return Scaffold(
      appBar: AppBar(title: Text('$level Topics')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (context, i) => Card(
          child: ListTile(
            leading: CircleAvatar(child: Text('${i + 1}')),
            title: Text(list[i]),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    LessonScreen(level: level, topic: list[i]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
