import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  Future<void> openForm(WidgetTester tester, ApiClient api) async {
    tester.view.physicalSize = const Size(500, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(api.close);
    await tester.pumpWidget(MyApp(apiClient: api));
    await tester.tap(find.text('Tambah Pengalaman'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
  }

  Future<void> login(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).at(0), 'owner');
    await tester.enterText(find.byType(TextFormField).at(1), 'password');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
  }

  Future<void> fillForm(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).at(0), ' Lab Assistant ');
    await tester.enterText(find.byType(TextFormField).at(1), ' Teaching ');
    await tester.enterText(
      find.byType(TextFormField).at(2),
      ' Helping students ',
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Part-Time').last);
    await tester.pumpAndSettle();
  }

  testWidgets('Login, validation, POST and refreshed list work together', (
    tester,
  ) async {
    Map<String, dynamic>? saved;
    var posts = 0;
    final api = ApiClient(
      client: MockClient((request) async {
        if (request.url.path.endsWith('auth/token/')) {
          return http.Response('{"token":"owner-token"}', 200);
        }
        expect(request.url.path, '/api/v1/experiences/');
        if (request.method == 'POST') {
          posts++;
          expect(request.headers['authorization'], 'Token owner-token');
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['title'], 'Teaching');
          expect(body['role'], 'Lab Assistant');
          expect(body['description'], 'Helping students');
          expect(body['category'], 'part-time');
          expect(body['ended_at'], isNull);
          expect(body.containsKey('id'), isFalse);
          expect(body.containsKey('started_at'), isFalse);
          saved = {...body, 'id': 'new-experience'};
          return http.Response(jsonEncode(saved), 201);
        }
        expect(saved, isNotNull);
        return http.Response(jsonEncode([saved]), 200);
      }),
    );
    await openForm(tester, api);
    await login(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(posts, 0);
    expect(find.text('Experience title cannot be empty!'), findsOneWidget);
    await fillForm(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Experience Added!'), findsOneWidget);
    expect(posts, 1);
    await tester.tap(find.widgetWithText(TextButton, 'Lihat Experience'));
    await tester.pumpAndSettle();
    expect(find.text('Experiences'), findsOneWidget);
    expect(find.text('Teaching'), findsOneWidget);
  });

  testWidgets('401 requests login again and preserves form for retry', (
    tester,
  ) async {
    var logins = 0;
    var posts = 0;
    var logouts = 0;
    final api = ApiClient(
      client: MockClient((request) async {
        if (request.url.path.endsWith('auth/token/')) {
          logins++;
          return http.Response('{"token":"token-$logins"}', 200);
        }
        if (request.url.path.endsWith('auth/logout/')) {
          logouts++;
          expect(request.headers['authorization'], 'Token token-1');
          return http.Response('{"detail":"Invalid token"}', 401);
        }
        posts++;
        if (posts == 1) return http.Response('{"detail":"Invalid token"}', 401);
        expect(request.headers['authorization'], 'Token token-2');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['title'], 'Teaching');
        return http.Response(jsonEncode({...body, 'id': 'saved'}), 201);
      }),
    );
    await openForm(tester, api);
    await login(tester);
    await fillForm(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    expect(logouts, 1);
    await login(tester);
    expect(posts, 1);
    expect(find.text(' Teaching '), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(posts, 2);
    expect(find.text('Experience Added!'), findsOneWidget);
  });

  testWidgets('Drawer Add Experience requires login', (tester) async {
    final api = ApiClient(
      client: MockClient((request) async {
        fail('Opening the login screen should not send a request.');
      }),
    );
    addTearDown(api.close);
    await tester.pumpWidget(MyApp(apiClient: api));
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    final addExperience = find.widgetWithText(ListTile, 'Add Experience');
    await tester.ensureVisible(addExperience);
    await tester.tap(addExperience);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });
}
