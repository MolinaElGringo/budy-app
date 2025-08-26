import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Budy — Home'),
        centerTitle: false,
      ),
      body: const Center(
        child: Text('Home — TODO: dashboard & budys list'),
      ),
    );
  }
}
