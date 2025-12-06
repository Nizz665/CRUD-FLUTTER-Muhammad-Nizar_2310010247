import 'package:flutter/material.dart';
import 'agenda_list.dart';
import 'toy_story_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Agenda App',
      theme: ToyStoryTheme.theme,
      home: const AgendaList(),
      debugShowCheckedModeBanner: false,
    );
  }     
}