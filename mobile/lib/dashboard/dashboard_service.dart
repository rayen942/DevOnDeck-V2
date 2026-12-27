import '../core/api_client.dart';

class OrganizationDashboardStats {
  const OrganizationDashboardStats({
    required this.publishedOffers,
    required this.messagesSent,
    required this.candidatesContacted,
  });

  final int publishedOffers;
  final int messagesSent;
  final int candidatesContacted;

  factory OrganizationDashboardStats.fromJson(Map<String, dynamic> json) {
    final publishedOffers = _asInt(json['publishedOffers']);
    final messagesSent = _asInt(json['messagesSent']);
    final candidatesContacted = _asInt(json['candidatesContacted']);
    if (publishedOffers == null || messagesSent == null || candidatesContacted == null) {
      throw ApiException('La réponse du tableau de bord est invalide.');
    }
    return OrganizationDashboardStats(
      publishedOffers: publishedOffers,
      messagesSent: messagesSent,
      candidatesContacted: candidatesContacted,
    );
  }
}

class DeveloperDashboardStats {
  const DeveloperDashboardStats({
    required this.profileCompletionPercentage,
    required this.unreadMessages,
  });

  final int profileCompletionPercentage;
  final int unreadMessages;

  factory DeveloperDashboardStats.fromJson(Map<String, dynamic> json) {
    final completion = _asInt(json['profileCompletionPercentage']);
    final unreadMessages = _asInt(json['unreadMessages']);
    if (completion == null || unreadMessages == null) {
      throw ApiException('La réponse du tableau de bord développeur est invalide.');
    }
    return DeveloperDashboardStats(
      profileCompletionPercentage: completion.clamp(0, 100),
      unreadMessages: unreadMessages,
    );
  }
}

class DashboardService {
  DashboardService(this._api);

  final ApiClient _api;

  Future<OrganizationDashboardStats> getOrganizationDashboard() async {
    final result = await _api.get(
      '/api/organization/dashboard',
      authenticated: true,
      fallbackMessage: 'Impossible de charger le tableau de bord.',
    );
    if (result is! Map<String, dynamic>) {
      throw ApiException('La réponse du serveur est invalide.');
    }
    return OrganizationDashboardStats.fromJson(result);
  }

  Future<DeveloperDashboardStats> getDeveloperDashboard() async {
    final result = await _api.get(
      '/api/developer/dashboard',
      authenticated: true,
      fallbackMessage: 'Impossible de charger votre tableau de bord.',
    );
    if (result is! Map<String, dynamic>) {
      throw ApiException('La réponse du serveur est invalide.');
    }
    return DeveloperDashboardStats.fromJson(result);
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}
