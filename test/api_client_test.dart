import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  const baseUrl = 'http://localhost:8000';

  group('ApiClient', () {
    test('getExperiences parses snake_case JSON and handles nulls', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), '$baseUrl/api/v1/experiences/');
        expect(request.headers['Accept'], 'application/json');

        return http.Response(
          jsonEncode([
            {
              'id': 'exp-1',
              'title': 'Software Engineering Intern',
              'description': 'Built Flutter and Django features.',
              'category': 'internship',
              'start_month': 6,
              'start_year': 2026,
              'end_month': null,
              'end_year': null,
              'is_ongoing': true,
              'logo': '',
              'period_display': 'Juni 2026 - Sekarang (Sedang berlangsung)',
              'star_count': 2,
              'is_starred': false,
              'starred_by_names': 'alice, bob',
            },
          ]),
          200,
        );
      });

      final api = ApiClient(client: mockClient, baseUrl: baseUrl);
      final experiences = await api.getExperiences();

      expect(experiences, hasLength(1));
      expect(experiences.first.id, 'exp-1');
      expect(experiences.first.title, 'Software Engineering Intern');
      expect(experiences.first.category, 'internship');
      expect(experiences.first.startMonth, 6);
      expect(experiences.first.endMonth, isNull);
      expect(experiences.first.isOngoing, isTrue);
      expect(experiences.first.starCount, 2);
    });

    test(
      'createExperience sends Token header and omits read-only fields',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.toString(), '$baseUrl/api/v1/experiences/');
          expect(request.headers['Authorization'], 'Token secret-token');
          expect(
            request.headers['Content-Type'],
            'application/json; charset=UTF-8',
          );

          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['title'], 'Research Assistant');
          expect(body['category'], 'research');
          expect(body['start_month'], 1);
          expect(body['start_year'], 2026);
          expect(body['is_ongoing'], isTrue);
          expect(body.containsKey('id'), isFalse);
          expect(body.containsKey('period_display'), isFalse);
          expect(body.containsKey('star_count'), isFalse);

          return http.Response(
            jsonEncode({
              'id': 'exp-2',
              'title': 'Research Assistant',
              'description': 'Assisted with ML experiments.',
              'category': 'research',
              'start_month': 1,
              'start_year': 2026,
              'end_month': null,
              'end_year': null,
              'is_ongoing': true,
              'logo': '',
              'period_display': 'Januari 2026 - Sekarang (Sedang berlangsung)',
              'star_count': 0,
              'is_starred': false,
              'starred_by_names': '',
            }),
            201,
          );
        });

        final api = ApiClient(client: mockClient, baseUrl: baseUrl);
        final created = await api.createExperience(
          const Experience(
            id: 'ignored-id',
            title: 'Research Assistant',
            description: 'Assisted with ML experiments.',
            category: 'research',
            startMonth: 1,
            startYear: 2026,
            isOngoing: true,
          ),
          token: 'secret-token',
        );

        expect(created.id, 'exp-2');
        expect(created.title, 'Research Assistant');
      },
    );

    test('deleteExperience sends DELETE with Token header', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'DELETE');
        expect(request.url.toString(), '$baseUrl/api/v1/experiences/exp-1/');
        expect(request.headers['Authorization'], 'Token secret-token');
        return http.Response('', 204);
      });

      final api = ApiClient(client: mockClient, baseUrl: baseUrl);
      await api.deleteExperience('exp-1', token: 'secret-token');
    });

    test('throws ApiException on 401 Unauthorized', () async {
      final mockClient = MockClient((request) async {
        return http.Response('{"detail":"Invalid token."}', 401);
      });

      final api = ApiClient(client: mockClient, baseUrl: baseUrl);
      await expectLater(
        () => api.deleteExperience('exp-1', token: 'expired-token'),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('obtainToken returns token and logout revokes token', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/v1/auth/token/') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['username'], 'admin');
          expect(body['password'], 'pass123');
          return http.Response(jsonEncode({'token': 'abc-token'}), 200);
        }
        if (request.url.path == '/api/v1/auth/logout/') {
          expect(request.headers['Authorization'], 'Token abc-token');
          return http.Response('', 204);
        }
        return http.Response('Not found', 404);
      });

      final api = ApiClient(client: mockClient, baseUrl: baseUrl);
      final token = await api.obtainToken('admin', 'pass123');
      expect(token, 'abc-token');

      await api.logout(token: token);
    });
  });
}
