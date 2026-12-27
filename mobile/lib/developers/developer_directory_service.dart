import '../core/api_client.dart';

class AvailableDeveloper {
  const AvailableDeveloper({
    required this.developerId,
    required this.profileId,
    this.prenom,
    this.nom,
    required this.title,
    this.city,
    this.experienceYears,
    required this.languages,
    this.matchPercent,
  });

  final int developerId;
  final int profileId;
  final String? prenom;
  final String? nom;
  final String title;
  final String? city;
  final int? experienceYears;
  final List<String> languages;
  final int? matchPercent;

  String get fullName {
    final parts = [prenom?.trim(), nom?.trim()].whereType<String>().where((p) => p.isNotEmpty);
    final name = parts.join(' ');
    return name.isEmpty ? 'Développeur' : name;
  }

  factory AvailableDeveloper.fromJson(Map<String, dynamic> json) {
    final developerId = _asInt(json['developerId']);
    final profileId = _asInt(json['profileId']);
    final title = json['title'];
    final languages = json['languages'];
    if (developerId == null || profileId == null || title is! String || languages is! List) {
      throw ApiException('La réponse du développeur est invalide.');
    }
    return AvailableDeveloper(
      developerId: developerId,
      profileId: profileId,
      prenom: json['prenom'] as String?,
      nom: json['nom'] as String?,
      title: title,
      city: json['city'] as String?,
      experienceYears: _asInt(json['experienceYears']),
      languages: languages.whereType<String>().toList(),
      matchPercent: _asInt(json['matchPercent']),
    );
  }
}

class AvailableDevelopersPage {
  const AvailableDevelopersPage({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.first,
    required this.last,
  });

  final List<AvailableDeveloper> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool first;
  final bool last;

  factory AvailableDevelopersPage.fromJson(Map<String, dynamic> json) {
    final content = json['content'];
    final page = _asInt(json['page']);
    final size = _asInt(json['size']);
    final totalElements = _asInt(json['totalElements']);
    final totalPages = _asInt(json['totalPages']);
    final first = json['first'];
    final last = json['last'];
    if (content is! List ||
        page == null ||
        size == null ||
        totalElements == null ||
        totalPages == null ||
        first is! bool ||
        last is! bool) {
      throw ApiException('La réponse de la liste des développeurs est invalide.');
    }
    return AvailableDevelopersPage(
      content: content.map((item) => AvailableDeveloper.fromJson(_asMap(item))).toList(),
      page: page,
      size: size,
      totalElements: totalElements,
      totalPages: totalPages,
      first: first,
      last: last,
    );
  }
}

class DeveloperDirectoryService {
  DeveloperDirectoryService(this._api);

  final ApiClient _api;

  Future<AvailableDevelopersPage> listDevelopers({
    String? q,
    List<String> languages = const [],
    List<String> frameworks = const [],
    int? offerId,
    String? sort,
    int page = 0,
    int size = 10,
  }) async {
    final params = <String, dynamic>{
      'page': page.toString(),
      'size': size.toString(),
    };
    final trimmedQ = q?.trim() ?? '';
    if (trimmedQ.isNotEmpty) {
      params['q'] = trimmedQ;
    }
    if (languages.isNotEmpty) {
      params['languages'] = languages;
    }
    if (frameworks.isNotEmpty) {
      params['frameworks'] = frameworks;
    }
    if (offerId != null) {
      params['offerId'] = offerId.toString();
      params['sort'] = (sort == null || sort.isEmpty) ? 'match' : sort;
    }
    final query = Uri(queryParameters: params).query;
    final result = await _api.get(
      '/api/developers?$query',
      authenticated: true,
      fallbackMessage: 'Impossible de charger les développeurs.',
    );
    return AvailableDevelopersPage.fromJson(_asMap(result));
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
