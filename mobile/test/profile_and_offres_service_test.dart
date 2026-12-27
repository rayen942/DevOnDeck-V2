import 'dart:convert';

import 'package:devondeck_mobile/core/api_client.dart';
import 'package:devondeck_mobile/offres/offre_service.dart';
import 'package:devondeck_mobile/profile/developer_profile_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'test_helpers.dart';

void main() {
  group('service profil développeur', () {
    test('crée et modifie le profil avec les contrats de l’API', () async {
      final calls = <http.Request>[];
      final deps = buildDeps((request) async {
        calls.add(request);
        if (request.method == 'POST') {
          return jsonResponse({
            'id': 8,
            'userId': 4,
            'title': 'Développeuse mobile',
            'city': null,
          }, 201);
        }
        return jsonResponse({
          'id': 8,
          'userId': 4,
          'title': 'Développeuse Flutter',
          'city': 'Tunis',
        }, 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour());

      final service = DeveloperProfileService(deps.api);
      final created = await service.createProfile(
          userId: 4, title: ' Développeuse mobile ');
      final updated = await service.updateProfile(
        profileId: created.id,
        title: ' Développeuse Flutter ',
        city: ' Tunis ',
        githubUrl: 'https://github.com/dev',
        linkedinUrl: 'https://www.linkedin.com/in/dev',
        experienceYears: 4,
      );

      expect(calls.map((request) => '${request.method} ${request.url.path}'), [
        'POST /api/profiles',
        'PUT /api/profiles/8',
      ]);
      expect(jsonDecode(calls.first.body), {
        'userId': 4,
        'title': 'Développeuse mobile',
        'city': null,
        'githubUrl': null,
        'linkedinUrl': null,
        'experienceYears': null,
      });
      expect(updated.title, 'Développeuse Flutter');
      expect(updated.city, 'Tunis');
      expect(jsonDecode(calls[1].body), {
        'title': 'Développeuse Flutter',
        'city': 'Tunis',
        'githubUrl': 'https://github.com/dev',
        'linkedinUrl': 'https://www.linkedin.com/in/dev',
        'experienceYears': 4,
      });
    });

    test('modifie les informations personnelles via le contrat Web', () async {
      http.Request? updateRequest;
      final deps = buildDeps((request) async {
        updateRequest = request;
        return jsonResponse({
          'id': 4,
          'profileId': 8,
          'prenom': 'Ada',
          'nom': 'Lovelace',
          'email': 'ada@example.com',
        }, 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour());
      final service = DeveloperProfileService(deps.api);

      final account = await service.updateAccount(
        prenom: ' Ada ',
        nom: ' Lovelace ',
      );

      expect(updateRequest!.url.path, '/api/developers/me');
      expect(jsonDecode(updateRequest!.body), {
        'prenom': 'Ada',
        'nom': 'Lovelace',
      });
      expect(account.prenom, 'Ada');
      expect(account.nom, 'Lovelace');
      expect(account.email, 'ada@example.com');
    });

    test('téléverse, télécharge et supprime le CV via les endpoints binaires',
        () async {
      final calls = <http.Request>[];
      final bytes = utf8.encode('%PDF-1.7');
      final deps = buildDeps((request) async {
        calls.add(request);
        if (request.method == 'PUT') {
          return jsonResponse(
              {'fileName': 'cv.pdf', 'sizeBytes': bytes.length}, 200);
        }
        if (request.method == 'GET') {
          return http.Response.bytes(
            bytes,
            200,
            headers: {
              'content-type': 'application/pdf',
              'content-disposition':
                  "attachment; filename=\"CV.pdf\"; filename*=UTF-8''CV%20r%C3%A9sum%C3%A9.pdf",
            },
          );
        }
        return http.Response('', 204);
      });
      deps.api.token = fakeJwt(expiry: inOneHour());
      final service = DeveloperProfileService(deps.api);

      final uploadedName = await service.uploadProfileCv(
        8,
        fileName: 'cv.pdf',
        bytes: bytes,
      );
      final downloaded = await service.downloadProfileCv(8);
      await service.deleteProfileCv(8);

      expect(uploadedName, 'cv.pdf');
      expect(calls[0].method, 'PUT');
      expect(calls[0].url.path, '/api/profiles/8/cv');
      expect(calls[0].url.queryParameters['fileName'], 'cv.pdf');
      expect(calls[0].headers['content-type'], 'application/pdf');
      expect(calls[0].bodyBytes, bytes);
      expect(downloaded.fileName, 'CV résumé.pdf');
      expect(downloaded.bytes, bytes);
      expect(calls.map((request) => request.method), ['PUT', 'GET', 'DELETE']);
    });

    test('refuse un CV qui n’est pas un PDF sans appeler l’API', () async {
      final deps =
          buildDeps((request) async => throw StateError('aucun appel attendu'));
      deps.api.token = fakeJwt(expiry: inOneHour());

      await expectLater(
        DeveloperProfileService(deps.api).uploadProfileCv(
          8,
          fileName: 'cv.pdf',
          bytes: utf8.encode('not-a-pdf'),
        ),
        throwsA(isA<ApiException>().having(
          (error) => error.message,
          'message',
          'Le fichier doit être un document PDF valide.',
        )),
      );
    });

    test('refuse 6 langages, doublons et biographie de plus de 500 caractères',
        () async {
      final deps =
          buildDeps((request) async => throw StateError('aucun appel attendu'));
      deps.api.token = fakeJwt(expiry: inOneHour());
      final service = DeveloperProfileService(deps.api);

      await expectLater(
        service.updateLanguages(
            8, ['Dart', 'Java', 'Kotlin', 'Swift', 'Go', 'Rust']),
        throwsA(isA<ApiException>().having(
          (error) => error.message,
          'message',
          'Vous ne pouvez pas ajouter plus de 5 langages.',
        )),
      );
      await expectLater(
        service.updateLanguages(8, ['Dart', 'dart']),
        throwsA(isA<ApiException>().having(
          (error) => error.message,
          'message',
          'La liste contient des langages en double.',
        )),
      );
      await expectLater(
        service.updateBio(8, 'a' * 501),
        throwsA(isA<ApiException>().having(
          (error) => error.message,
          'message',
          'La biographie ne doit pas dépasser 500 caractères.',
        )),
      );
    });

    test('lit et met à jour langages, compétences et biographie', () async {
      final calls = <http.Request>[];
      final deps = buildDeps((request) async {
        calls.add(request);
        switch ('${request.method} ${request.url.path}') {
          case 'GET /api/profiles/8/languages':
            return jsonResponse({
              'languages': ['Dart']
            }, 200);
          case 'PUT /api/profiles/8/languages':
            return jsonResponse({
              'languages': ['Dart', 'Kotlin']
            }, 200);
          case 'GET /api/profiles/8/skills':
            return jsonResponse([], 200);
          case 'PUT /api/profiles/8/skills':
            return jsonResponse(
                {'id': 3, 'name': 'Flutter', 'type': 'FRAMEWORK'}, 200);
          case 'DELETE /api/profiles/8/skills/3':
            return http.Response('', 204);
          case 'GET /api/profiles/8/bio':
            return jsonResponse({'bio': ''}, 200);
          case 'PUT /api/profiles/8/bio':
            return jsonResponse({'bio': 'Développeuse Flutter'}, 200);
        }
        return jsonResponse({'message': 'Introuvable.'}, 404);
      });
      deps.api.token = fakeJwt(expiry: inOneHour());
      final service = DeveloperProfileService(deps.api);

      expect(await service.getLanguages(8), ['Dart']);
      expect(await service.updateLanguages(8, ['Dart', 'Kotlin']),
          ['Dart', 'Kotlin']);
      expect(await service.getSkills(8), isEmpty);
      final skill = await service.addSkill(
        8,
        name: ' Flutter ',
        type: ProfileSkillType.framework,
      );
      await service.removeSkill(8, skill.id);
      expect(await service.getBio(8), '');
      expect(await service.updateBio(8, 'Développeuse Flutter'),
          'Développeuse Flutter');

      expect(calls.map((request) => '${request.method} ${request.url.path}'), [
        'GET /api/profiles/8/languages',
        'PUT /api/profiles/8/languages',
        'GET /api/profiles/8/skills',
        'PUT /api/profiles/8/skills',
        'DELETE /api/profiles/8/skills/3',
        'GET /api/profiles/8/bio',
        'PUT /api/profiles/8/bio',
      ]);
    });
  });

  group('service offres', () {
    test('publie, liste, modifie et supprime sur les endpoints organisation',
        () async {
      final calls = <http.Request>[];
      final deps = buildDeps((request) async {
        calls.add(request);
        if (request.method == 'GET') {
          return jsonResponse([
            {
              'id': 12,
              'title': 'Développeur Flutter',
              'description': 'Créer une application.',
              'skills': ['Flutter'],
            }
          ], 200);
        }
        if (request.method == 'DELETE') return http.Response('', 204);
        return jsonResponse({
          'id': 12,
          'title': 'Développeur Flutter',
          'description': 'Créer une application.',
          'secteur': 'Tech',
          'ville': 'Tunis',
          'skills': ['Flutter'],
        }, request.method == 'POST' ? 201 : 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');
      final service = OffreService(deps.api);

      await service.createOffre(
        title: ' Développeur Flutter ',
        description: ' Créer une application. ',
        skills: [' Flutter '],
        secteur: ' Tech ',
        ville: ' Tunis ',
      );
      expect((await service.listOffres()).single.id, 12);
      expect(
        (await service.updateOffre(
          12,
          title: 'Développeur Flutter',
          description: 'Créer une application.',
          skills: ['Flutter'],
        ))
            .skills,
        ['Flutter'],
      );
      await service.deleteOffre(12);

      expect(calls.map((request) => '${request.method} ${request.url.path}'), [
        'POST /api/organisation/offres',
        'GET /api/organisation/offres',
        'PUT /api/organisation/offres/12',
        'DELETE /api/organisation/offres/12',
      ]);
      expect(jsonDecode(calls.first.body), {
        'title': 'Développeur Flutter',
        'description': 'Créer une application.',
        'skills': ['Flutter'],
        'secteur': 'Tech',
        'ville': 'Tunis',
      });
    });
  });

  test('les requêtes protégées ajoutent le jeton', () async {
    late http.Request captured;
    final deps = buildDeps((request) async {
      captured = request;
      return jsonResponse({
        'id': 2,
        'profileId': 8,
        'prenom': 'Ada',
        'nom': 'Lovelace',
        'email': 'ada@example.com',
      }, 200);
    });
    deps.api.token = fakeJwt(expiry: inOneHour());

    await DeveloperProfileService(deps.api).getAccount();

    expect(captured.headers['authorization'], startsWith('Bearer '));
    expect(captured.method, 'GET');
    expect(captured.url.path, '/api/developers/me');
  });
}
