import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'note_model.dart';

class NotesStorageException implements Exception {
  final String message;
  NotesStorageException(this.message);

  @override
  String toString() => message;
}

class NotesRepository {
  static const String _webKey = 'notes_json_storage';
  final Future<Directory> Function()? directoryProvider;

  NotesRepository({this.directoryProvider});

  Future<File> _getFile() async {
    final dir = directoryProvider != null
        ? await directoryProvider!()
        : await getApplicationDocumentsDirectory();
    return File('/notes.json');
  }

  Future<List<Note>> load() async {
    try {
      String content;
      if (kIsWeb) {
        final prefs = await SharedPreferences.getInstance();
        content = prefs.getString(_webKey) ?? '';
      } else {
        final file = await _getFile();
        if (!await file.exists()) return [];
        content = await file.readAsString();
      }

      if (content.trim().isEmpty) return [];

      final decoded = jsonDecode(content);
      if (decoded is! List) {
        throw NotesStorageException('Пошкоджений формат файлу нотаток.');
      }

      return decoded
          .map((item) => Note.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } on FormatException {
      throw NotesStorageException('Помилка читання нотаток: файл JSON пошкоджено.');
    } on TypeError {
      throw NotesStorageException('Помилка структури даних у файлі нотаток.');
    } catch (e) {
      if (e is NotesStorageException) rethrow;
      throw NotesStorageException('Не вдалося завантажити нотатки: ');
    }
  }

  Future<void> save(Note note) async {
    final notes = await load();
    final index = notes.indexWhere((n) => n.id == note.id);
    if (index >= 0) {
      notes[index] = note;
    } else {
      notes.insert(0, note);
    }
    await _writeNotes(notes);
  }

  Future<void> delete(String id) async {
    final notes = await load();
    notes.removeWhere((n) => n.id == id);
    await _writeNotes(notes);
  }

  Future<void> _writeNotes(List<Note> notes) async {
    final jsonString = jsonEncode(notes.map((n) => n.toJson()).toList());
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_webKey, jsonString);
    } else {
      final file = await _getFile();
      await file.writeAsString(jsonString);
    }
  }
}
