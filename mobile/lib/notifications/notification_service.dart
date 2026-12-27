import '../core/api_client.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.message,
    required this.read,
    required this.createdAt,
  });

  final int id;
  final String message;
  final bool read;
  final String createdAt;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final message = json['message'];
    final read = json['read'];
    final createdAt = json['createdAt'];
    if (id is! num ||
        message is! String ||
        read is! bool ||
        createdAt is! String) {
      throw ApiException('La réponse de notification est invalide.');
    }
    return AppNotification(
      id: id.toInt(),
      message: message,
      read: read,
      createdAt: createdAt,
    );
  }

  AppNotification withRead(bool value) => AppNotification(
        id: id,
        message: message,
        read: value,
        createdAt: createdAt,
      );
}

class NotificationService {
  NotificationService(this._api);

  final ApiClient _api;

  Future<List<AppNotification>> listNotifications() async {
    final result = await _api.get(
      '/api/notifications',
      authenticated: true,
      fallbackMessage: 'Impossible de charger vos notifications.',
    );
    if (result is! List) {
      throw ApiException('La réponse de la liste des notifications est invalide.');
    }
    return result.map((item) {
      if (item is! Map<String, dynamic>) {
        throw ApiException('La réponse du serveur est invalide.');
      }
      return AppNotification.fromJson(item);
    }).toList();
  }

  Future<AppNotification> markAsRead(int notificationId) async {
    final result = await _api.put(
      '/api/notifications/$notificationId/read',
      authenticated: true,
      fallbackMessage: 'Impossible de marquer cette notification comme lue.',
    );
    if (result is! Map<String, dynamic>) {
      throw ApiException('La réponse de notification est invalide.');
    }
    return AppNotification.fromJson(result);
  }
}
