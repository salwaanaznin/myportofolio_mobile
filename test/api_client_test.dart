import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  const baseUrl = 'http://localhost:8000';

  const education = Education(
    title: 'Universitas Indonesia',
    description: 'Undergraduate student',
    major: 'Information Systems',
    degree: 'S1',
  );

  final educationJson = {
    'id': '550e8400-e29b-41d4-a716-446655440000',
    'title': 'Universitas Indonesia',
    'description': 'Undergraduate student',
    'major': 'Information Systems',
    'degree': 'S1',
    'thumbnail': '',
  };

  group('Education JSON serialization', () {
    test('fromJson parses Education fields correctly', () {
      final result = Education.fromJson(educationJson);

      expect(result.id, educationJson['id']);
      expect(result.title, 'Universitas Indonesia');
      expect(result.description, 'Undergraduate student');
      expect(result.major, 'Information Systems');
      expect(result.degree, 'S1');
      expect(result.thumbnail, '');
    });

    test('optional fields use empty string when null', () {
      final result = Education.fromJson({
        ...educationJson,
        'major': null,
        'thumbnail': null,
      });

      expect(result.major, '');
      expect(result.thumbnail, '');
    });

    test('toJson excludes server-generated ID', () {
      final result = Education.fromJson(educationJson);
      final json = result.toJson();

      expect(json.containsKey('id'), isFalse);
      expect(json['title'], education.title);
      expect(json['degree'], education.degree);
    });
  });

  group('Education API GET', () {
    test('getEducations returns a public list', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/education/');
        expect(request.headers.containsKey('authorization'), isFalse);

        return http.Response(
          jsonEncode([educationJson]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = ApiClient(client: client, baseUrl: baseUrl);

      final result = await api.getEducations();

      expect(result.length, 1);
      expect(result.first.title, education.title);
      expect(result.first.major, education.major);
    });

    test('getEducations handles an empty list', () async {
      final client = MockClient((request) async {
        return http.Response('[]', 200);
      });

      final api = ApiClient(client: client, baseUrl: baseUrl);

      final result = await api.getEducations();

      expect(result, isEmpty);
    });

    test('getEducations throws ApiException on server error', () async {
      final client = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      final api = ApiClient(client: client, baseUrl: baseUrl);

      await expectLater(
        api.getEducations(),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            500,
          ),
        ),
      );
    });
  });

  group('Education API POST', () {
    test('createEducation sends token and valid JSON', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/education/');
        expect(request.headers['authorization'], 'Token test-token');
        expect(request.headers['content-type'], contains('application/json'));

        final body = jsonDecode(request.body) as Map<String, dynamic>;

        expect(body['title'], education.title);
        expect(body['description'], education.description);
        expect(body['major'], education.major);
        expect(body['degree'], education.degree);
        expect(body['thumbnail'], education.thumbnail);
        expect(body.containsKey('id'), isFalse);

        return http.Response(
          jsonEncode(educationJson),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = ApiClient(client: client, baseUrl: baseUrl);

      final result = await api.createEducation(education, token: 'test-token');

      expect(result.id, educationJson['id']);
      expect(result.title, education.title);
    });

    test('createEducation throws ApiException on 401', () async {
      final client = MockClient((request) async {
        return http.Response('{"detail":"Invalid token."}', 401);
      });

      final api = ApiClient(client: client, baseUrl: baseUrl);

      await expectLater(
        api.createEducation(education, token: 'invalid-token'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            401,
          ),
        ),
      );
    });

    test('createEducation handles invalid input response', () async {
      final client = MockClient((request) async {
        return http.Response('{"title":["This field is required."]}', 400);
      });

      final api = ApiClient(client: client, baseUrl: baseUrl);

      await expectLater(
        api.createEducation(education, token: 'test-token'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            400,
          ),
        ),
      );
    });
  });
}
