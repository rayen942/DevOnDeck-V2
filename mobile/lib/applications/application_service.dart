import '../core/api_client.dart';

class DeveloperApplication {
  const DeveloperApplication({
    required this.id,
    required this.jobOfferId,
    required this.organisation,
    required this.offer,
    required this.appliedAt,
    required this.status,
  });

  final int id;
  final int jobOfferId;
  final String organisation;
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

  factory DeveloperApplication.fromJson(Map<String, dynamic> json) {
    final id = _asInt(json['id']);
    final jobOfferId = _asInt(json['jobOfferId']);
    final organisation = json['organisation'];
    final offer = json['offer'];
    final appliedAt = json['appliedAt'];
    final status = json['status'];
    if (id == null ||
        jobOfferId == null ||
        organisation is! String ||
        offer is! String ||
        appliedAt is! String ||
        status is! String) {
      throw ApiException('La réponse de candidature est invalide.');
    }
    return DeveloperApplication(
      id: id,
      jobOfferId: jobOfferId,
      organisation: organisation,
      offer: offer,
      appliedAt: appliedAt,
      status: status,
    );
  }
}

class ApplicationService {
  ApplicationService(this._api);

  final ApiClient _api;

  Future<List<DeveloperApplication>> listApplications() async {
    final result = await _api.get(
      '/api/developer/applications',
      authenticated: true,
      fallbackMessage: 'Impossible de charger vos candidatures.',
    );
    if (result is! List) {
      throw ApiException('La réponse de la liste des candidatures est invalide.');
    }
    return result.map((item) {
      if (item is! Map<String, dynamic>) {
        throw ApiException('La réponse du serveur est invalide.');
      }
      return DeveloperApplication.fromJson(item);
    }).toList();
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}
