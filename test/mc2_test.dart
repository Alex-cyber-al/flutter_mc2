import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_mc2/task1_search/search_history_service.dart';
import 'package:flutter_mc2/task1_search/search_screen.dart';
import 'package:flutter_mc2/task3_users/users_repository.dart';
import 'package:flutter_mc2/task4_cart/cart.dart';

void main() {
  group('Cart unit tests', () {
    test('1. Порожній кошик має count == 0', () {
      final cart = Cart();
      expect(cart.count, 0);
    });

    test('2. Додавання товарів сумує кількість однакових позицій', () {
      final cart = Cart();
      cart.add('apple', 2);
      cart.add('apple', 3);
      cart.add('banana');
      expect(cart.count, 6);
    });

    test('3. Видалення товару зменшує загальну кількість', () {
      final cart = Cart();
      cart.add('apple', 2);
      cart.add('banana', 4);
      cart.remove('apple');
      expect(cart.count, 4);
    });

    test('4. Додавання кількості <= 0 кидає ArgumentError', () {
      final cart = Cart();
      expect(() => cart.add('apple', 0), throwsArgumentError);
      expect(() => cart.add('apple', -5), throwsArgumentError);
    });
  });

  testWidgets('Widget test: введений запит з’являється в історії пошуку', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final service = SearchHistoryService(prefs);

    await tester.pumpWidget(MaterialApp(home: SearchScreen(service: service)));

    await tester.enterText(find.byKey(const Key('search_input')), 'Flutter testing');
    await tester.tap(find.byKey(const Key('search_button')));
    await tester.pumpAndSettle();

    expect(find.text('Flutter testing'), findsOneWidget);
  });

  group('UsersRepository tests with MockClient', () {
    test('Успішна відповідь 200 повертає список користувачів', () async {
      final mockClient = MockClient((request) async {
        final payload = jsonEncode([
          {
            'id': 1,
            'name': 'Leanne Graham',
            'email': 'Sincere@april.biz',
            'address': {
              'street': 'Kulas Light',
              'suite': 'Apt. 556',
              'city': 'Gwenborough',
              'zipcode': '92998-3874',
            }
          }
        ]);
        return http.Response(payload, 200);
      });

      final repo = UsersRepository(client: mockClient);
      final result = await repo.fetchUsers();

      expect(result.users.length, 1);
      expect(result.users.first.name, 'Leanne Graham');
      expect(result.users.first.address.city, 'Gwenborough');
      expect(result.isFromCache, false);
    });

    test('Відповідь зі статусом 500 кидає HttpException', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      final repo = UsersRepository(client: mockClient);
      expect(() => repo.fetchUsers(), throwsA(isA<HttpException>()));
    });
  });
}
