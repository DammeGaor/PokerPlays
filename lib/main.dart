import 'package:flutter/material.dart';
import 'pages/home_page.dart';

void main() {
  runApp(
    MaterialApp(
      title: 'Poker Plays',
      theme: ThemeData(colorSchemeSeed: const Color.fromARGB(255, 0, 139, 86)),
      home: const HomePage()
    )
  );
}