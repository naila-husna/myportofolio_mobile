import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/experience_detail_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  ApiClient api() => ApiClient(
    client: MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/v1/experiences/');
      expect(request.headers.containsKey('authorization'), isFalse);
      return http.Response(
        jsonEncode([
          {
            'id': 'first-experience',
            'title': 'Volunteer',
            'description': 'Social project',
            'category': 'volunteer',
          },
          {
            'id': 'second-experience',
            'title': 'Internship',
            'role': 'Software Engineer',
            'description': 'Building applications',
            'category': 'internship',
            'started_at': '2026-11-01T00:00:00Z',
            'ended_at': null,
          },
        ]),
        200,
      );
    }),
  );

  testWidgets('Home opens public list and passes the selected experience', (
    tester,
  ) async {
    final client = api();
    addTearDown(client.close);
    await tester.pumpWidget(MyApp(apiClient: client));
    await tester.tap(find.text('Lihat Experience'));
    await tester.pumpAndSettle();
    expect(find.text('Volunteer'), findsOneWidget);
    await tester.tap(find.text('Internship'));
    await tester.pumpAndSettle();
    expect(find.byType(ExperienceDetailScreen), findsOneWidget);
    expect(find.text('ID: second-experience'), findsOneWidget);
    expect(find.text('Position: Software Engineer'), findsOneWidget);
    expect(find.text('End Date: Present'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Volunteer'), findsOneWidget);
  });

  testWidgets('Drawer opens experiences and returns to Home', (tester) async {
    final client = api();
    addTearDown(client.close);
    await tester.pumpWidget(MyApp(apiClient: client));
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Lihat Experience'));
    await tester.pumpAndSettle();
    expect(find.text('Experiences'), findsOneWidget);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Home'));
    await tester.pumpAndSettle();
    expect(find.text('MyPortfolio'), findsOneWidget);
  });
}
