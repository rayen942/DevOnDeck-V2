import '../core/api_client.dart';

class Offre {
  const Offre({
    required this.id,
    required this.title,
    required this.description,
    required this.skills,
    this.secteur,
    this.ville,
    this.createdAt,
  });

  final int id;
  final String title;
  final String description;
  final List<String> skills;
  final String? secteur;
  final String? ville;
  final DateTime? createdAt;

  factory Offre.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final description = json['description'];
    final skills = json['skills'];
    final createdAtValue = json['createdAt'];
    if (id is! num || title is! String || description is! String || skills is! List) {
      throw ApiException('La réponse de l’offre est invalide.');
    }
    final createdAt = createdAtValue == null
        ? null
        : createdAtValue is String
            ? DateTime.tryParse(createdAtValue)
            : null;
    if (createdAtValue != null && createdAt == null) {
      throw ApiException('La date de publication de l’offre est invalide.');
    }
    return Offre(
      id: id.toInt(),
      title: title,
      description: description,
      skills: skills.map((value) => value as String).toList(),
      secteur: json['secteur'] as String?,
      ville: json['ville'] as String?,
      createdAt: createdAt,
    );
  }
}

class OffreService {
  OffreService(this._api);

  final ApiClient _api;
  static const _path = '/api/organisation/offres';

  Future<List<Offre>> listOffres() async {
    final result = await _api.get(
      _path,
      authenticated: true,
      fallbackMessage: 'Impossible de charger vos offres.',
    );
    if (result is! List) throw ApiException('La réponse de la liste des offres est invalide.');
    return result.map((item) => Offre.fromJson(_asMap(item))).toList();
  }

  Future<Offre> createOffre({
    required String title,
    required String description,
    required List<String> skills,
    String? secteur,
    String? ville,
  }) async {
    final result = await _api.post(
      _path,
      authenticated: true,
      body: _body(title, description, skills, secteur, ville),
      fallbackMessage: 'La publication de l’offre a échoué.',
    );
    return Offre.fromJson(_asMap(result));
  }

  Future<Offre> updateOffre(
    int id, {
    required String title,
    required String description,
    required List<String> skills,
    String? secteur,
    String? ville,
  }) async {
    final result = await _api.put(
      '$_path/$id',
      authenticated: true,
      body: _body(title, description, skills, secteur, ville),
      fallbackMessage: 'La modification de l’offre a échoué.',
    );
    return Offre.fromJson(_asMap(result));
  }

  Future<void> deleteOffre(int id) async {
    await _api.delete(
      '$_path/$id',
      authenticated: true,
      fallbackMessage: 'La suppression de l’offre a échoué.',
    );
  }

  Map<String, dynamic> _body(
    String title,
    String description,
    List<String> skills,
    String? secteur,
    String? ville,
  ) {
    return {
      'title': title.trim(),
      'description': description.trim(),
      'skills': skills.map((skill) => skill.trim()).where((skill) => skill.isNotEmpty).toList(),
      'secteur': _cleanOptional(secteur),
      'ville': _cleanOptional(ville),
    };
  }
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  throw ApiException('La réponse du serveur est invalide.');
}

String? _cleanOptional(String? value) {
  final cleaned = value?.trim() ?? '';
  return cleaned.isEmpty ? null : cleaned;
}
