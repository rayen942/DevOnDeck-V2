import '../core/api_client.dart';

class DeveloperAccount {
  const DeveloperAccount({required this.id, this.profileId});

  final int id;
  final int? profileId;

  factory DeveloperAccount.fromJson(Map<String, dynamic> json) {
    final id = _asInt(json['id']);
    if (id == null) {
      throw ApiException('La réponse du compte développeur est invalide.');
    }
    return DeveloperAccount(id: id, profileId: _asInt(json['profileId']));
  }
}

class DeveloperProfile {
  const DeveloperProfile({
    required this.id,
    required this.userId,
    required this.title,
    this.city,
  });

  final int id;
  final int userId;
  final String title;
  final String? city;

  factory DeveloperProfile.fromJson(Map<String, dynamic> json) {
    final id = _asInt(json['id']);
    final userId = _asInt(json['userId']);
    final title = json['title'];
    if (id == null || userId == null || title is! String) {
      throw ApiException('La réponse du profil développeur est invalide.');
    }
    return DeveloperProfile(
      id: id,
      userId: userId,
      title: title,
      city: json['city'] as String?,
    );
  }
}

enum ProfileSkillType {
  competence('COMPETENCE', 'Compétence'),
  framework('FRAMEWORK', 'Framework'),
  bibliotheque('BIBLIOTHEQUE', 'Bibliothèque');

  const ProfileSkillType(this.apiValue, this.label);
  final String apiValue;
  final String label;
}

class ProfileSkill {
  const ProfileSkill({required this.id, required this.name, required this.type});

  final int id;
  final String name;
  final ProfileSkillType type;

  factory ProfileSkill.fromJson(Map<String, dynamic> json) {
    final id = _asInt(json['id']);
    final name = json['name'];
    final type = ProfileSkillType.values.where((value) => value.apiValue == json['type']);
    if (id == null || name is! String || type.isEmpty) {
      throw ApiException('La réponse de la compétence est invalide.');
    }
    return ProfileSkill(id: id, name: name, type: type.first);
  }
}

class DeveloperProfileService {
  DeveloperProfileService(this._api);

  final ApiClient _api;

  Future<DeveloperAccount> getAccount() async {
    final result = await _api.get(
      '/api/developers/me',
      authenticated: true,
      fallbackMessage: 'Impossible de récupérer vos informations personnelles.',
    );
    return DeveloperAccount.fromJson(_asMap(result));
  }

  Future<DeveloperProfile?> getCurrentProfile() async {
    final account = await getAccount();
    final profileId = account.profileId;
    if (profileId == null) return null;
    return getProfile(profileId);
  }

  Future<DeveloperProfile> getProfile(int profileId) async {
    final result = await _api.get(
      '/api/profiles/$profileId',
      authenticated: true,
      fallbackMessage: 'Impossible de récupérer le profil.',
    );
    return DeveloperProfile.fromJson(_asMap(result));
  }

  Future<DeveloperProfile> createProfile({
    required int userId,
    required String title,
    String? city,
  }) async {
    final result = await _api.post(
      '/api/profiles',
      authenticated: true,
      body: {
        'userId': userId,
        'title': title.trim(),
        'city': _cleanOptional(city),
        'githubUrl': null,
        'linkedinUrl': null,
        'experienceYears': null,
      },
      fallbackMessage: 'Impossible de créer le profil.',
    );
    return DeveloperProfile.fromJson(_asMap(result));
  }

  Future<DeveloperProfile> updateProfile({
    required int profileId,
    required String title,
    String? city,
  }) async {
    final result = await _api.put(
      '/api/profiles/$profileId',
      authenticated: true,
      body: {
        'title': title.trim(),
        'city': _cleanOptional(city),
        'githubUrl': null,
        'linkedinUrl': null,
        'experienceYears': null,
      },
      fallbackMessage: 'Impossible de modifier le profil.',
    );
    return DeveloperProfile.fromJson(_asMap(result));
  }

  Future<List<String>> getLanguages(int profileId) async {
    final result = await _api.get(
      '/api/profiles/$profileId/languages',
      authenticated: true,
      fallbackMessage: 'Impossible de récupérer les langages.',
    );
    final languages = _asMap(result)['languages'];
    if (languages is! List) throw ApiException('La réponse des langages est invalide.');
    return languages.map((value) => value as String).toList();
  }

  Future<List<String>> updateLanguages(int profileId, List<String> languages) async {
    final cleaned = languages.map((value) => value.trim()).toList();
    if (cleaned.length > 5) {
      throw ApiException('Vous ne pouvez pas ajouter plus de 5 langages.');
    }
    if (cleaned.any((value) => value.isEmpty)) {
      throw ApiException('Un langage ne peut pas être vide.');
    }
    if (cleaned.map((value) => value.toLowerCase()).toSet().length != cleaned.length) {
      throw ApiException('La liste contient des langages en double.');
    }
    final result = await _api.put(
      '/api/profiles/$profileId/languages',
      authenticated: true,
      body: {'languages': cleaned},
      fallbackMessage: 'Impossible de mettre à jour les langages.',
    );
    final updated = _asMap(result)['languages'];
    if (updated is! List) throw ApiException('La réponse des langages est invalide.');
    return updated.map((value) => value as String).toList();
  }

  Future<List<ProfileSkill>> getSkills(int profileId) async {
    final result = await _api.get(
      '/api/profiles/$profileId/skills',
      authenticated: true,
      fallbackMessage: 'Impossible de récupérer les compétences.',
    );
    if (result is! List) throw ApiException('La réponse des compétences est invalide.');
    return result.map((item) => ProfileSkill.fromJson(_asMap(item))).toList();
  }

  Future<ProfileSkill> addSkill(
    int profileId, {
    required String name,
    required ProfileSkillType type,
  }) async {
    final result = await _api.put(
      '/api/profiles/$profileId/skills',
      authenticated: true,
      body: {'name': name.trim(), 'type': type.apiValue},
      fallbackMessage: 'Impossible d’ajouter la compétence.',
    );
    return ProfileSkill.fromJson(_asMap(result));
  }

  Future<void> removeSkill(int profileId, int skillId) async {
    await _api.delete(
      '/api/profiles/$profileId/skills/$skillId',
      authenticated: true,
      fallbackMessage: 'Impossible de supprimer la compétence.',
    );
  }

  Future<String> getBio(int profileId) async {
    final result = await _api.get(
      '/api/profiles/$profileId/bio',
      authenticated: true,
      fallbackMessage: 'Impossible de récupérer la biographie.',
    );
    final bio = _asMap(result)['bio'];
    if (bio is! String) throw ApiException('La réponse de la biographie est invalide.');
    return bio;
  }

  Future<String> updateBio(int profileId, String bio) async {
    if (bio.length > 500) {
      throw ApiException('La biographie ne doit pas dépasser 500 caractères.');
    }
    final result = await _api.put(
      '/api/profiles/$profileId/bio',
      authenticated: true,
      body: {'bio': bio},
      fallbackMessage: 'Impossible d’enregistrer la biographie.',
    );
    final updated = _asMap(result)['bio'];
    if (updated is! String) throw ApiException('La réponse de la biographie est invalide.');
    return updated;
  }
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  throw ApiException('La réponse du serveur est invalide.');
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}

String? _cleanOptional(String? value) {
  final cleaned = value?.trim() ?? '';
  return cleaned.isEmpty ? null : cleaned;
}
