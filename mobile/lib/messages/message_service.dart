import '../core/api_client.dart';

class SentMessage {
  const SentMessage({
    required this.id,
    required this.senderOrganisationId,
    required this.recipientDeveloperId,
    required this.content,
    required this.sentAt,
    required this.read,
  });

  final int id;
  final int senderOrganisationId;
  final int recipientDeveloperId;
  final String content;
  final String sentAt;
  final bool read;

  factory SentMessage.fromJson(Map<String, dynamic> json) {
    final id = _asInt(json['id']);
    final senderOrganisationId = _asInt(json['senderOrganisationId']);
    final recipientDeveloperId = _asInt(json['recipientDeveloperId']);
    final content = json['content'];
    final sentAt = json['sentAt'];
    final read = json['read'];
    if (id == null ||
        senderOrganisationId == null ||
        recipientDeveloperId == null ||
        content is! String ||
        sentAt is! String ||
        read is! bool) {
      throw ApiException('La réponse du message est invalide.');
    }
    return SentMessage(
      id: id,
      senderOrganisationId: senderOrganisationId,
      recipientDeveloperId: recipientDeveloperId,
      content: content,
      sentAt: sentAt,
      read: read,
    );
  }
}

class ReceivedMessage {
  const ReceivedMessage({
    required this.id,
    required this.senderOrganisationId,
    required this.senderOrganisationName,
    required this.content,
    required this.sentAt,
    required this.read,
  });

  final int id;
  final int senderOrganisationId;
  final String senderOrganisationName;
  final String content;
  final String sentAt;
  final bool read;

  factory ReceivedMessage.fromJson(Map<String, dynamic> json) {
    final id = _asInt(json['id']);
    final senderOrganisationId = _asInt(json['senderOrganisationId']);
    final content = json['content'];
    final sentAt = json['sentAt'];
    final read = json['read'];
    if (id == null ||
        senderOrganisationId == null ||
        content is! String ||
        sentAt is! String ||
        read is! bool) {
      throw ApiException('La réponse du message reçu est invalide.');
    }
    return ReceivedMessage(
      id: id,
      senderOrganisationId: senderOrganisationId,
      senderOrganisationName: (json['senderOrganisationName'] as String?) ?? 'Organisation',
      content: content,
      sentAt: sentAt,
      read: read,
    );
  }
}

class MessageService {
  MessageService(this._api);

  final ApiClient _api;

  static const int maxMessageLength = 5000;

  Future<SentMessage> sendMessage({
    required int recipientDeveloperId,
    required String content,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      throw ApiException('Le message ne peut pas être vide.');
    }
    if (trimmed.length > maxMessageLength) {
      throw ApiException('Le message ne peut pas dépasser $maxMessageLength caractères.');
    }
    final result = await _api.post(
      '/api/messages',
      authenticated: true,
      body: {
        'recipientDeveloperId': recipientDeveloperId,
        'content': trimmed,
      },
      fallbackMessage: 'Votre message n’a pas pu être envoyé.',
    );
    if (result is! Map<String, dynamic>) {
      throw ApiException('La réponse du serveur est invalide.');
    }
    return SentMessage.fromJson(result);
  }

  Future<List<ReceivedMessage>> listReceivedMessages() async {
    final result = await _api.get(
      '/api/messages/received',
      authenticated: true,
      fallbackMessage: 'Impossible de charger vos messages.',
    );
    if (result is! List) {
      throw ApiException('La réponse des messages reçus est invalide.');
    }
    return result.map((item) {
      if (item is! Map<String, dynamic>) {
        throw ApiException('La réponse du serveur est invalide.');
      }
      return ReceivedMessage.fromJson(item);
    }).toList();
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}
