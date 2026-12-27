import '../core/api_client.dart';

class OrganisationApplication {
  const OrganisationApplication({
    required this.id,
    required this.jobOfferId,
    required this.developerId,
    required this.developerFirstName,
    required this.developerLastName,
    required this.developerEmail,
    required this.offer,
    required this.appliedAt,
    required this.status,
  });

  final int id;
  final int jobOfferId;
  final int developerId;
  final String developerFirstName;
  final String developerLastName;
  final String developerEmail;
  final String offer;
  final String appliedAt;
  final String status;

  String get statusLabel {
    switch (status) {
      case 'PENDING':
        return 'En attente';
      case 'ACCEPTED':
        return 'Acceptée';
      case 'REJECTED':
        return 'Refusée';
      default:
        return status;
    }
  }

  OrganisationApplication withStatus(String value) => OrganisationApplication(
        id: id,
        jobOfferId: jobOfferId,
        developerId: developerId,
        developerFirstName: developerFirstName,
        developerLastName: developerLastName,
        developerEmail: developerEmail,
        offer: offer,
        appliedAt: appliedAt,
        status: value,
      );

  factory OrganisationApplication.fromJson(Map<String, dynamic> json) {
    final id = _asInt(json['id']);
    final jobOfferId = _asInt(json['jobOfferId']);
    final developerId = _asInt(json['developerId']);
    final firstName = json['developerFirstName'];
    final lastName = json['developerLastName'];
    final email = json['developerEmail'];
    final offer = json['offer'];
    final appliedAt = json['appliedAt'];
    final status = json['status'];
    if (id == null ||
        jobOfferId == null ||
        developerId == null ||
        firstName is! String ||
        lastName is! String ||
        email is! String ||
        offer is! String ||
        appliedAt is! String ||
        status is! String ||
        !_isKnownStatus(status)) {
      throw ApiException('La réponse de candidature reçue est invalide.');
    }
    return OrganisationApplication(
      id: id,
      jobOfferId: jobOfferId,
      developerId: developerId,
      developerFirstName: firstName,
      developerLastName: lastName,
      developerEmail: email,
      offer: offer,
      appliedAt: appliedAt,
      status: status,
    );
  }
}

class OrganisationApplicationService {
  OrganisationApplicationService(this._api);

  final ApiClient _api;

  Future<List<OrganisationApplication>> listApplications() async {
    final result = await _api.get(
      '/api/organisation/applications',
      authenticated: true,
      fallbackMessage: 'Impossible de charger les candidatures reçues.',
    );
    if (result is! List) {
      throw ApiException('La réponse de la liste des candidatures est invalide.');
    }
    return result.map((item) {
      if (item is! Map<String, dynamic>) {
        throw ApiException('La réponse du serveur est invalide.');
      }
      return OrganisationApplication.fromJson(item);
    }).toList();
  }

  Future<String> updateStatus(int applicationId, String status) async {
    if (status != 'ACCEPTED' && status != 'REJECTED') {
      throw ArgumentError.value(status, 'status', 'Statut de candidature invalide.');
    }
    final result = await _api.put(
      '/api/organisation/applications/$applicationId/status',
      body: {'status': status},
      authenticated: true,
      fallbackMessage: 'Impossible de mettre à jour cette candidature.',
    );
    if (result is! Map<String, dynamic> || !_isKnownStatus(result['status'])) {
      throw ApiException('Le serveur a renvoyé un statut de candidature invalide.');
    }
    return result['status'] as String;
  }
}

bool _isKnownStatus(dynamic value) =>
    value == 'PENDING' || value == 'ACCEPTED' || value == 'REJECTED';

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}
