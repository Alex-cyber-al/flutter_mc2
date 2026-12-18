import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'user_model.dart';

class UsersFetchResult {
  final List<User> users;
  final bool isFromCache;

  UsersFetchResult({required this.users, this.isFromCache = false});
}

class UsersRepository {
  static const String _cacheKey = 'cached_users_response';
 static final Uri _endpoint = Uri.https('jsonplaceholder.typicode.com', '/users');

  final http.Client client;
  final SharedPreferences? prefs;

  UsersRepository({required this.client, this.prefs});

  Future<UsersFetchResult> fetchUsers() async {
    try {
      final response = await client
          .get(_endpoint)
          .timeout(const Duration(seconds: 5));

      if (response.statusCode != 200) {
        throw HttpException('РџРѕРјРёР»РєР° СЃРµСЂРІРµСЂР°: РєРѕРґ ${response.statusCode}');
      }

      await prefs?.setString(_cacheKey, response.body);
      final users = _parseUsers(response.body);
      return UsersFetchResult(users: users, isFromCache: false);
    } on SocketException { return _loadFromCacheOrThrow('Немає підключення до мережі.'); } on http.ClientException {
      return _loadFromCacheOrThrow('РќРµРјР°С” РїС–РґРєР»СЋС‡РµРЅРЅСЏ РґРѕ РјРµСЂРµР¶С–.');
    } on TimeoutException {
      return _loadFromCacheOrThrow('РџРµСЂРµРІРёС‰РµРЅРѕ С‡Р°СЃ РѕС‡С–РєСѓРІР°РЅРЅСЏ (5 СЃРµРє).');
    } catch (e) {
      rethrow;
    }
  }

  UsersFetchResult _loadFromCacheOrThrow(String networkError) {
    final cachedJson = prefs?.getString(_cacheKey);
    if (cachedJson != null && cachedJson.isNotEmpty) {
      return UsersFetchResult(
        users: _parseUsers(cachedJson),
        isFromCache: true,
      );
    }
    throw Exception('$networkError Р—Р±РµСЂРµР¶РµРЅРёР№ РєРµС€ РІС–РґСЃСѓС‚РЅС–Р№.');
  }

  List<User> _parseUsers(String rawJson) {
    final List<dynamic> list = jsonDecode(rawJson) as List<dynamic>;
    return list
        .map((e) => User.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
