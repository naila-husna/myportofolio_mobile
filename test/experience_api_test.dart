import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  const baseUrl = 'https://portfolio.example.com';
  final entry = <String, dynamic>{
    'id': 'experience-id',
    'title': 'Asisten – Praktikum',
    'role': '',
    'description': 'Membantu mahasiswa.',
    'category': 'part-time',
    'thumbnail': null,
    'started_at': '2026-11-30T00:00:00Z',
    'ended_at': null,
  };

  test(
    'GET experiences is public and reads UTF-8 and nullable fields',
    () async {
      final api = ApiClient(
        baseUrl: baseUrl,
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.toString(), '$baseUrl/api/v1/experiences/');
          expect(request.headers.containsKey('authorization'), isFalse);
          return http.Response.bytes(utf8.encode(jsonEncode([entry])), 200);
        }),
      );
      addTearDown(api.close);

      final experiences = await api.getExperiences();
      expect(experiences, hasLength(1));
      expect(experiences.single.title, entry['title']);
      expect(experiences.single.startedAt, DateTime.utc(2026, 11, 30));
      expect(experiences.single.endedAt, isNull);
      expect(experiences.single.thumbnail, isNull);
    },
  );

  test('POST sends token and excludes server-controlled fields', () async {
    final api = ApiClient(
      baseUrl: baseUrl,
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), '$baseUrl/api/v1/experiences/');
        expect(request.headers['authorization'], 'Token owner-token');
        expect(request.headers['content-type'], contains('application/json'));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body.containsKey('id'), isFalse);
        expect(body.containsKey('started_at'), isFalse);
        expect(body['category'], 'part-time');
        expect(body['ended_at'], '2026-11-01T00:00:00.000Z');
        return http.Response(jsonEncode({...entry, ...body}), 201);
      }),
    );
    addTearDown(api.close);

    final created = await api.createExperience(
      Experience(
        id: 'client-id',
        title: 'Asisten Praktikum',
        description: 'Membantu mahasiswa.',
        category: 'part-time',
        startedAt: DateTime.utc(2000),
        endedAt: DateTime.utc(2026, 11, 1),
      ),
      token: 'owner-token',
    );
    expect(created.id, 'experience-id');
    expect(created.startedAt, DateTime.utc(2026, 11, 30));
    expect(created.endedAt, DateTime.utc(2026, 11, 1));
  });

  test('HTTP failures preserve status and message for the screen', () async {
    for (final status in [400, 401, 403, 500]) {
      final api = ApiClient(
        client: MockClient(
          (request) async => http.Response('API error', status),
        ),
      );
      addTearDown(api.close);
      final error = isA<ApiException>()
          .having((e) => e.statusCode, 'statusCode', status)
          .having((e) => e.message, 'message', 'API error');
      await expectLater(api.getExperiences(), throwsA(error));
      await expectLater(
        api.createExperience(
          const Experience(title: 'Asisten', description: 'Praktikum'),
          token: 'invalid-token',
        ),
        throwsA(error),
      );
    }
  });
}
