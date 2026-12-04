import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'package:user_api_provider/models/user.dart';
import 'package:user_api_provider/providers/user_provider.dart';
import 'package:user_api_provider/screens/user_list_screen.dart';
import 'package:user_api_provider/services/api_service.dart';

void main() {
  final sampleUserJson = [
    {
      'id': 1,
      'name': 'Leanne Graham',
      'username': 'Bret',
      'email': 'Sincere@april.biz',
      'phone': '1-770-736-8031 x56442',
      'website': 'hildegard.org',
      'company': {
        'name': 'Romaguera-Crona',
        'catchPhrase': 'Multi-layered client-server neural-net',
        'bs': 'harness real-time e-markets',
      },
    },
  ];

  testWidgets('UserListScreen menampilkan daftar user dari UserProvider',
      (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(jsonEncode(sampleUserJson), 200);
    });
    final apiService = ApiService(client: mockClient);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => UserProvider(apiService: apiService),
        child: const MaterialApp(
          home: UserListScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Daftar Pengguna'), findsOneWidget);
    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('@Bret'), findsOneWidget);
    expect(find.text('Sincere@april.biz'), findsOneWidget);
  });

  test('User.fromJson mem-parsing JSON dengan benar', () {
    final user = User.fromJson(sampleUserJson.first);
    expect(user.id, 1);
    expect(user.name, 'Leanne Graham');
    expect(user.initial, 'L');
    expect(user.company.name, 'Romaguera-Crona');
  });
}
