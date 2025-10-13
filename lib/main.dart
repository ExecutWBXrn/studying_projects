import 'package:flutter/material.dart';
import 'package:learningtestproject/page/home_screen.dart';
import 'package:learningtestproject/page/edit_screen.dart';

void main() {
  runApp(
    MaterialApp(
      initialRoute: '/',
      routes: {
        '/': (context) => HomeScreen(),
        '/edit': (context) => EditScreen(),
      },
    ),
  );
}
