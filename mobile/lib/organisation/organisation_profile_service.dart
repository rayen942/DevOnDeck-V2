import '../core/api_client.dart';

class OrganisationProfile {
  const OrganisationProfile({
    required this.raisonSociale,
    required this.secteur,
    required this.ville,
    required this.email,
    this.siteWeb,
  });

  final String raisonSociale;
  final String secteur;
  final String ville;
  final String email;
  final String? siteWeb;

  factory OrganisationProfile.fromJson(Map<dynamic, dynamic> json) {
    final raisonSociale = json['raisonSociale'];
    final secteur = json['secteur'];
    final ville = json['ville'];
    final email = json['email'];
    final siteWeb = json['siteWeb'];
    if (raisonSociale is! String ||
        secteur is! String ||
        ville is! String ||
        email is! String ||
        (siteWeb != null && siteWeb is! String)) {
      throw ApiException('Impossible de charger le profil organisation.');
    }
    return OrganisationProfile(
      raisonSociale: raisonSociale,
      secteur: secteur,
      ville: ville,
      email: email,
      siteWeb: siteWeb as String?,
    );
  }
}

class OrganisationProfileService {
  OrganisationProfileService(this._api);

  final ApiClient _api;

  Future<OrganisationProfile> getProfile() async {
    final result = await _api.get(
      '/api/organisation/session',
      authenticated: true,
      fallbackMessage: 'Impossible de charger le profil organisation.',
    );
    if (result is! Map) {
      throw ApiException('Impossible de charger le profil organisation.');
    }
    return OrganisationProfile.fromJson(result);
  }

  Future<OrganisationProfile> updateProfile({
    required String raisonSociale,
    required String secteur,
    required String ville,
    String? siteWeb,
  }) async {
    final result = await _api.put(
      '/api/organisation/session',
      authenticated: true,
      body: {
        'raisonSociale': raisonSociale.trim(),
        'secteur': secteur.trim(),
        'ville': ville.trim(),
        'siteWeb': _blankToNull(siteWeb),
      },
      fallbackMessage: 'Impossible de mettre à jour le profil organisation.',
    );
    if (result is! Map) {
      throw ApiException('Impossible de mettre à jour le profil organisation.');
    }
    return OrganisationProfile.fromJson(result);
  }

  static String? _blankToNull(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}
