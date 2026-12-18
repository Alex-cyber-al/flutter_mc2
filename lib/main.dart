import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'task1_search/search_history_service.dart';
import 'task1_search/search_screen.dart';
import 'task2_notes/notes_repository.dart';
import 'task2_notes/notes_screen.dart';
import 'task3_users/users_repository.dart';
import 'task3_users/users_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(MyApp(prefs: prefs));
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;

  const MyApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Advanced МК2',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: HomeMenuScreen(prefs: prefs),
    );
  }
}

class HomeMenuScreen extends StatelessWidget {
  final SharedPreferences prefs;

  const HomeMenuScreen({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Модульний контроль 2')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SearchScreen(service: SearchHistoryService(prefs)),
              ),
            ),
            child: const Text('Завдання 1: Історія пошуку'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NotesScreen(repository: NotesRepository()),
              ),
            ),
            child: const Text('Завдання 2: Нотатки у файлі'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => UsersScreen(
                  repository: UsersRepository(client: http.Client(), prefs: prefs),
                ),
              ),
            ),
            child: const Text('Завдання 3: Мережа та офлайн-режим'),
          ),
        ],
      ),
    );
  }
}
