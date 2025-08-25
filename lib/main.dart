// Entry point of the application. Initializes Flutter bindings and runs MyApp.

import 'package:flutter/material.dart';
import 'src/app/app.dart'; // <- Our real app root (provides services + MaterialApp)

// ⬇️ Use your package name from pubspec.yaml instead of "application"
import 'package:application/src/app/app.dart';

void main() {
  // Ensure bindings/plugins are ready before booting the app.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp()); // <- Use the MyApp defined in src/app/app.dart
}

/* -------------------------------------------------------------------------- */
/*  BELOW: Flutter template kept for reference (commented out, not deleted).   */
/*  If you ever need the counter sample again, you can re-enable it.          */
/* -------------------------------------------------------------------------- */

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Flutter Demo',
//       theme: ThemeData(
//         // This is the theme of your application.
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//       ),
//       home: const MyHomePage(title: 'Flutter Demo Home Page'),
//     );
//   }
// }

// class MyHomePage extends StatefulWidget {
//   const MyHomePage({super.key, required this.title});

//   final String title;

//   @override
//   State<MyHomePage> createState() => _MyHomePageState();
// }

// class _MyHomePageState extends State<MyHomePage> {
//   int _counter = 0;

//   void _incrementCounter() {
//     setState(() {
//       _counter++;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//         title: Text(widget.title),
//       ),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: <Widget>[
//             const Text('You have pushed the button this many times:'),
//             Text('$_counter', style: Theme.of(context).textTheme.headlineMedium),
//           ],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: _incrementCounter,
//         tooltip: 'Increment',
//         child: const Icon(Icons.add),
//       ),
//     );
//   }
// }