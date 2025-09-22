import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget{
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String today = DateTime.now.toString().split(' ')[0];
    return Scaffold(
      appBar: AppBar(title: const Text('О приложении')),
      body: Center(
        child: Text('Это приложение создано как тест. Сегодня: $today'),
      ),
    );
  }
}