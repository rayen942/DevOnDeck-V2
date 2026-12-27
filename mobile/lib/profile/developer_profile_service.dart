import '../core/api_client.dart';
import 'dart:convert';
import 'dart:typed_data';

class DeveloperAccount {
  const DeveloperAccount({
    required this.id,
    required this.prenom,
    required this.nom,
    required this.email,
    this.profileId,
  });

  final int id;
  final int? profileId;
  final String prenom;
  final String nom;
  final String email;

  factory DeveloperAccount.fromJson(Map<String, dynamic> json) {
    final id = _asInt(json['id']);
    final prenom = json['prenom'];
    final nom = json['nom'];
    final email = json['email'];
    if (id == null || prenom is! String || nom is! String || email is! String) {
      throw ApiException('La réponse du compte développeur est invalide.');
    }
    return DeveloperAccount(
      id: id,
      profileId: _asInt(json['profileId']),
      prenom: prenom,
      nom: nom,
      email: email,
    );
  }
}

class DeveloperProfile {
  const DeveloperProfile({
    required this.id,
    required this.userId,
    required this.title,
    this.city,
    this.githubUrl,
    this.linkedinUrl,
    this.experienceYears,
    this.hasCv = false,
  });

  final int id;
  final int userId;
  final String title;
  final String? city;
  final String? githubUrl;
  final String? linkedinUrl;
  final int? experienceYears;
  final bool hasCv;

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
      githubUrl: json['githubUrl'] as String?,
      linkedinUrl: json['linkedinUrl'] as String?,
      experienceYears: _asInt(json['experienceYears']),
      hasCv: json['hasCv'] == true,
    );
  }
}

enum ProfileSkillType {
  framework('FRAMEWORK', 'Framework'),
  bibliotheque('BIBLIOTHEQUE', 'Bibliothèque'),
  competence('COMPETENCE', 'Compétence');

  const ProfileSkillType(this.apiValue, this.label);
  final String apiValue;
  final String label;
}

class ProfileSkill {
  const ProfileSkill(
      {required this.id, required this.name, required this.type});

  final int id;
  final String name;
  final ProfileSkillType type;

  factory ProfileSkill.fromJson(Map<String, dynamic> json) {
    final id = _asInt(json['id']);
    final name = json['name'];
    final type = ProfileSkillType.values
        .where((value) => value.apiValue == json['type']);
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

  Future<DeveloperAccount> updateAccount({
    required String prenom,
    required String nom,
  }) async {
    final cleanedPrenom = prenom.trim();
    final cleanedNom = nom.trim();
    if (cleanedPrenom.isEmpty || cleanedNom.isEmpty) {
      throw ApiException('Le prénom et le nom sont obligatoires.');
    }
    if (cleanedPrenom.length > 100 || cleanedNom.length > 100) {
      throw ApiException(
          'Le prénom et le nom ne peuvent pas dépasser 100 caractères.');
    }
    final result = await _api.put(
      '/api/developers/me',
      authenticated: true,
      body: {'prenom': cleanedPrenom, 'nom': cleanedNom},
      fallbackMessage:
          'Impossible de mettre à jour vos informations personnelles.',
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
    required String? githubUrl,
    required String? linkedinUrl,
    required int? experienceYears,
  }) async {
    final result = await _api.put(
      '/api/profiles/$profileId',
      authenticated: true,
      body: {
        'title': title.trim(),
        'city': _cleanOptional(city),
        'githubUrl': _cleanOptional(githubUrl),
        'linkedinUrl': _cleanOptional(linkedinUrl),
        'experienceYears': experienceYears,
      },
      fallbackMessage: 'Impossible de modifier le profil.',
    );
    return DeveloperProfile.fromJson(_asMap(result));
  }

  Future<String> uploadProfileCv(
    int profileId, {
    required String fileName,
    required List<int> bytes,
  }) async {
    if (!fileName.toLowerCase().endsWith('.pdf')) {
      throw ApiException('Choisissez un fichier PDF.');
    }
    if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024) {
      throw ApiException(bytes.isEmpty
          ? 'Le fichier CV est vide.'
          : 'Le CV ne doit pas dépasser 5 Mo.');
    }
    if (utf8.decode(bytes.take(5).toList(), allowMalformed: true) != '%PDF-') {
      throw ApiException('Le fichier doit être un document PDF valide.');
    }
    final path = Uri(
      path: '/api/profiles/$profileId/cv',
      queryParameters: {'fileName': fileName},
    ).toString();
    final result = await _api.putBytes(
      path,
      body: bytes,
      contentType: 'application/pdf',
      authenticated: true,
      fallbackMessage: 'Impossible de téléverser le CV.',
    );
    final response = _asMap(result);
    final savedName = response['fileName'];
    if (savedName is! String) {
      throw ApiException('La réponse du téléversement du CV est invalide.');
    }
    return savedName;
  }

  Future<DownloadedProfileCv> downloadProfileCv(int profileId) async {
    final response = await _api.getBytes(
      '/api/profiles/$profileId/cv',
      authenticated: true,
      fallbackMessage: 'Impossible de télécharger le CV.',
    );
    return DownloadedProfileCv(
      fileName: _fileNameFromDisposition(
        response.headers['content-disposition'],
      ),
      bytes: Uint8List.fromList(response.bodyBytes),
    );
  }

  Future<void> deleteProfileCv(int profileId) async {
    await _api.delete(
      '/api/profiles/$profileId/cv',
      authenticated: true,
      fallbackMessage: 'Impossible de supprimer le CV.',
    );
  }

  Future<List<String>> getLanguages(int profileId) async {
    final result = await _api.get(
      '/api/profiles/$profileId/languages',
      authenticated: true,
      fallbackMessage: 'Impossible de récupérer les langages.',
    );
    final languages = _asMap(result)['languages'];
    if (languages is! List) {
      throw ApiException('La réponse des langages est invalide.');
    }
    return languages.map((value) => value as String).toList();
  }

  Future<List<String>> updateLanguages(
      int profileId, List<String> languages) async {
    final cleaned = languages.map((value) => value.trim()).toList();
    if (cleaned.length > 5) {
      throw ApiException('Vous ne pouvez pas ajouter plus de 5 langages.');
    }
    if (cleaned.any((value) => value.isEmpty)) {
      throw ApiException('Un langage ne peut pas être vide.');
    }
    if (cleaned.map((value) => value.toLowerCase()).toSet().length !=
        cleaned.length) {
      throw ApiException('La liste contient des langages en double.');
    }
    final result = await _api.put(
      '/api/profiles/$profileId/languages',
      authenticated: true,
      body: {'languages': cleaned},
      fallbackMessage: 'Impossible de mettre à jour les langages.',
    );
    final updated = _asMap(result)['languages'];
    if (updated is! List) {
      throw ApiException('La réponse des langages est invalide.');
    }
    return updated.map((value) => value as String).toList();
  }

  Future<List<ProfileSkill>> getSkills(int profileId) async {
    final result = await _api.get(
      '/api/profiles/$profileId/skills',
      authenticated: true,
      fallbackMessage: 'Impossible de récupérer les compétences.',
    );
    if (result is! List) {
      throw ApiException('La réponse des compétences est invalide.');
    }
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
    if (bio is! String) {
      throw ApiException('La réponse de la biographie est invalide.');
    }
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
    if (updated is! String) {
      throw ApiException('La réponse de la biographie est invalide.');
    }
    return updated;
  }
}

class DownloadedProfileCv {
  const DownloadedProfileCv({required this.fileName, required this.bytes});

  final String fileName;
  final Uint8List bytes;
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  throw ApiException('La réponse du serveur est invalide.');
}

String _fileNameFromDisposition(String? disposition) {
  final encoded = RegExp(
    r"filename\*=UTF-8''([^;]+)",
    caseSensitive: false,
  ).firstMatch(disposition ?? '')?.group(1);
  if (encoded != null) {
    try {
      return Uri.decodeComponent(encoded);
    } on FormatException {
      // Fall back to the regular filename below.
    }
  }
  final regular = RegExp(
    r'filename="?([^";]+)"?',
    caseSensitive: false,
  ).firstMatch(disposition ?? '')?.group(1);
  return regular ?? 'CV.pdf';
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
