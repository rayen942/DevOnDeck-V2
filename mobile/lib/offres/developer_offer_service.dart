import '../core/api_client.dart';

class DeveloperOffer {
  const DeveloperOffer({
    required this.id,
    required this.title,
    required this.organisation,
    required this.description,
    required this.skills,
    this.ville,
    this.secteur,
    this.createdAt,
  });

  final int id;
  final String title;
  final String organisation;
  final String description;
  final List<String> skills;
  final String? ville;
  final String? secteur;
  final String? createdAt;

  factory DeveloperOffer.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final organisation = json['organisation'];
    final description = json['description'];
    final skills = json['skills'];
    if (id is! num ||
        title is! String ||
        organisation is! String ||
        description is! String ||
        skills is! List ||
        skills.any((skill) => skill is! String)) {
      throw ApiException('La réponse de l’offre est invalide.');
    }
    return DeveloperOffer(
      id: id.toInt(),
      title: title,
      organisation: organisation,
      description: description,
      skills: skills.cast<String>(),
      ville: json['ville'] as String?,
      secteur: json['secteur'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }
}

class DeveloperOfferService {
  DeveloperOfferService(this._api);

  final ApiClient _api;

  Future<List<DeveloperOffer>> listOffers() async {
    final result = await _api.get(
      '/api/developer/offers',
      authenticated: true,
      fallbackMessage: 'Impossible de charger les offres.',
    );
    if (result is! List) {
      throw ApiException('La réponse de la liste des offres est invalide.');
    }
    return result.map((item) {
      if (item is! Map<String, dynamic>) {
        throw ApiException('La réponse du serveur est invalide.');
      }
      return DeveloperOffer.fromJson(item);
    }).toList();
  }

  Future<void> applyToOffer(int offerId) async {
    await _api.post(
      '/api/developer/applications',
      authenticated: true,
      body: {'jobOfferId': offerId},
      fallbackMessage: 'Impossible d’envoyer votre candidature.',
    );
  }
}
