import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'package:user_api_provider/models/post.dart';
import 'package:user_api_provider/models/user.dart';
import 'package:user_api_provider/providers/post_provider.dart';
import 'package:user_api_provider/providers/user_provider.dart';
import 'package:user_api_provider/screens/post_list_screen.dart';
import 'package:user_api_provider/screens/user_detail_screen.dart';
import 'package:user_api_provider/screens/user_list_screen.dart';
import 'package:user_api_provider/services/api_service.dart';

void main() {
  final sampleUsersJson = [
    {
      'id': 1,
      'name': 'Leanne Graham',
      'username': 'Bret',
      'email': 'Sincere@april.biz',
      'address': {
        'street': 'Kulas Light',
        'suite': 'Apt. 556',
        'city': 'Gwenborough',
        'zipcode': '92998-3874',
        'geo': {'lat': '-37.3159', 'lng': '81.1496'},
      },
      'phone': '1-770-736-8031 x56442',
      'website': 'hildegard.org',
      'company': {
        'name': 'Romaguera-Crona',
        'catchPhrase': 'Multi-layered client-server neural-net',
        'bs': 'harness real-time e-markets',
      },
    },
    {
      'id': 2,
      'name': 'Ervin Howell',
      'username': 'Antonette',
      'email': 'Shanna@melissa.tv',
      'address': {
        'street': 'Victor Plains',
        'suite': 'Suite 879',
        'city': 'Wisokyburgh',
        'zipcode': '90566-7771',
        'geo': {'lat': '-43.9509', 'lng': '-34.4618'},
      },
      'phone': '010-692-6593 x09125',
      'website': 'anastasia.net',
      'company': {
        'name': 'Deckow-Crist',
        'catchPhrase': 'Proactive didactic contingency',
        'bs': 'synergize scalable supply-chains',
      },
    },
  ];

  final samplePostsJson = [
    {
      'userId': 1,
      'id': 1,
      'title': 'sunt aut facere repellat provident occaecati',
      'body': 'quia et suscipit suscipit recusandae consequuntur',
    },
    {
      'userId': 1,
      'id': 2,
      'title': 'qui est esse',
      'body': 'est rerum tempore vitae sequi sint nihil',
    },
  ];

  MockClient buildMockClient({
    VoidCallback? onUsersFetch,
    VoidCallback? onPostsFetch,
  }) {
    return MockClient((request) async {
      if (request.url.path == '/users') {
        onUsersFetch?.call();
        return http.Response(jsonEncode(sampleUsersJson), 200);
      }
      if (request.url.path == '/users/1') {
        return http.Response(jsonEncode(sampleUsersJson.first), 200);
      }
      if (request.url.path == '/posts') {
        onPostsFetch?.call();
        return http.Response(jsonEncode(samplePostsJson), 200);
      }
      return http.Response('Not Found', 404);
    });
  }

  group('Model JSON serialization', () {
    test('User.fromJson mem-parsing address, geo, dan company dengan benar', () {
      final user = User.fromJson(sampleUsersJson.first);
      expect(user.id, 1);
      expect(user.name, 'Leanne Graham');
      expect(user.initial, 'L');
      expect(user.address?.city, 'Gwenborough');
      expect(user.address?.geo.lat, '-37.3159');
      expect(user.company.name, 'Romaguera-Crona');
      expect(user.toJson()['address']['geo']['lng'], '81.1496');
    });

    test('Post.fromJson mem-parsing field userId, id, title, dan body', () {
      final post = Post.fromJson(samplePostsJson.first);
      expect(post.userId, 1);
      expect(post.id, 1);
      expect(post.title, 'sunt aut facere repellat provident occaecati');
      expect(post.toJson()['id'], 1);
    });
  });

  group('ApiService', () {
    test('getUsers dan getPosts mengembalikan daftar model', () async {
      final api = ApiService(client: buildMockClient());
      final users = await api.getUsers();
      final posts = await api.getPosts();

      expect(users, hasLength(2));
      expect(posts, hasLength(2));
      expect(posts.first.title, contains('sunt aut facere'));
    });

    test('menangani status error dan TimeoutException', () async {
      final api500 = ApiService(
        client: MockClient((_) async => http.Response('Server Error', 500)),
      );
      expect(api500.getUsers(), throwsException);

      final apiTimeout = ApiService(
        client: MockClient((_) => throw TimeoutException('timeout')),
      );
      expect(apiTimeout.getPosts(), throwsException);
    });
  });

  group('UserProvider caching & search', () {
    test('fetchUsers menggunakan cache dan Force Refresh memuat ulang', () async {
      int apiCalls = 0;
      final provider = UserProvider(
        apiService: ApiService(
          client: buildMockClient(onUsersFetch: () => apiCalls++),
        ),
      );

      await provider.fetchUsers();
      expect(apiCalls, 1);
      expect(provider.isDataLoaded, isTrue);
      expect(provider.fetchCount, 1);

      // Pemanggilan kedua tidak melakukan request API lagi
      await provider.fetchUsers();
      expect(apiCalls, 1);
      expect(provider.fetchCount, 1);

      // Force refresh memuat ulang dari API
      await provider.fetchUsers(forceRefresh: true);
      expect(apiCalls, 2);
      expect(provider.fetchCount, 2);
    });

    test('setSearchQuery memfilter berdasarkan nama dan email', () async {
      final provider = UserProvider(
        apiService: ApiService(client: buildMockClient()),
      );
      await provider.fetchUsers();

      provider.setSearchQuery('leanne');
      expect(provider.users, hasLength(1));
      expect(provider.users.first.name, 'Leanne Graham');

      provider.setSearchQuery('melissa.tv');
      expect(provider.users, hasLength(1));
      expect(provider.users.first.name, 'Ervin Howell');

      provider.setSearchQuery('');
      expect(provider.users, hasLength(2));
    });
  });

  group('Widget & Navigation Tests (Latihan 1-5)', () {
    testWidgets('Pencarian, Force Refresh, Detail Screen, dan PostListScreen',
        (WidgetTester tester) async {
      int userFetchCalls = 0;
      final apiService = ApiService(
        client: buildMockClient(onUsersFetch: () => userFetchCalls++),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => UserProvider(apiService: apiService),
            ),
            ChangeNotifierProvider(
              create: (_) => PostProvider(apiService: apiService),
            ),
          ],
          child: const MaterialApp(
            home: UserListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Daftar user tampil & cache aktif
      expect(find.text('Leanne Graham'), findsOneWidget);
      expect(find.text('Ervin Howell'), findsOneWidget);
      expect(find.textContaining('Cache aktif'), findsOneWidget);
      expect(userFetchCalls, 1);

      // Latihan 2: Pencarian real-time
      await tester.enterText(find.byType(TextField), 'melissa.tv');
      await tester.pump();
      expect(find.text('Ervin Howell'), findsOneWidget);
      expect(find.text('Leanne Graham'), findsNothing);

      // Reset pencarian
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();
      expect(find.text('Leanne Graham'), findsOneWidget);

      // Latihan 5: Force Refresh memanggil API lagi
      await tester.tap(find.text('Force Refresh'));
      await tester.pumpAndSettle();
      expect(userFetchCalls, 2);
      expect(find.textContaining('Fetch #2'), findsOneWidget);

      // Latihan 4: Navigasi ke UserDetailScreen
      await tester.tap(find.text('Leanne Graham'));
      await tester.pumpAndSettle();
      expect(find.byType(UserDetailScreen), findsOneWidget);
      expect(find.text('Kulas Light'), findsOneWidget);
      expect(find.text('Lat: -37.3159, Lng: 81.1496'), findsOneWidget);
      expect(find.text('Romaguera-Crona'), findsOneWidget);

      // Kembali ke daftar user & buka PostListScreen (Latihan 1)
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Daftar Postingan'));
      await tester.pumpAndSettle();

      expect(find.byType(PostListScreen), findsOneWidget);
      expect(find.text('Daftar Postingan'), findsOneWidget);
      expect(
        find.text('sunt aut facere repellat provident occaecati'),
        findsOneWidget,
      );
    });
  });
}
