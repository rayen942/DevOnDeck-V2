import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../core/api_client.dart';
import '../core/date_formatters.dart';
import '../messages/message_service.dart';
import '../notifications/notification_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';

class DeveloperMessagesScreen extends StatefulWidget {
  const DeveloperMessagesScreen({
    super.key,
    required this.deps,
    this.onNotificationsChanged,
  });

  final AppDependencies deps;
  final VoidCallback? onNotificationsChanged;

  @override
  State<DeveloperMessagesScreen> createState() =>
      _DeveloperMessagesScreenState();
}

class _DeveloperMessagesScreenState extends State<DeveloperMessagesScreen> {
  late Future<_MessagesPageData> _page;
  List<AppNotification>? _notifications;
  int? _updatingId;
  String? _actionError;

  @override
  void initState() {
    super.initState();
    _page = _loadPage();
  }

  Future<_MessagesPageData> _loadPage() async {
    final messagesFuture = widget.deps.messageService.listReceivedMessages();
    final notificationsFuture =
        widget.deps.notificationService.listNotifications();
    final messages = await messagesFuture;
    final notifications = await notificationsFuture;
    _notifications = notifications;
    if (mounted) widget.onNotificationsChanged?.call();
    return _MessagesPageData(messages, notifications);
  }

  void _reload() {
    setState(() {
      _notifications = null;
      _actionError = null;
      _page = _loadPage();
    });
  }

  Future<void> _markAsRead(AppNotification notification) async {
    setState(() {
      _updatingId = notification.id;
      _actionError = null;
    });
    try {
      final updated =
          await widget.deps.notificationService.markAsRead(notification.id);
      if (!mounted) return;
      setState(() {
        _notifications = (_notifications ?? const [])
            .map((item) => item.id == updated.id ? updated : item)
            .toList();
      });
      widget.onNotificationsChanged?.call();
    } on ApiException catch (error) {
      if (mounted) setState(() => _actionError = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _actionError =
              'Impossible de marquer cette notification comme lue.',
        );
      }
    } finally {
      if (mounted) setState(() => _updatingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        title: const Text('Espace développeur'),
        actions: [
          IconButton(
            key: const Key('messages-refresh'),
            tooltip: 'Actualiser',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<_MessagesPageData>(
          future: _page,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return _pageList([
                _heading(),
                const SizedBox(height: 24),
                const AppCard(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      Text('Chargement...'),
                    ],
                  ),
                ),
              ]);
            }
            if (snapshot.hasError) {
              final error = snapshot.error;
              return _pageList([
                _heading(),
                const SizedBox(height: 24),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        error is ApiException
                            ? error.message
                            : 'Impossible de charger vos messages et notifications.',
                        style: const TextStyle(color: errorRed),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        key: const Key('messages-retry'),
                        onPressed: _reload,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              ]);
            }

            final data = snapshot.requireData;
            final notifications = _notifications ?? data.notifications;
            return _pageList([
              _heading(),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Icon(Icons.inbox_outlined, color: brandColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Messages reçus (${data.messages.length})',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: inkColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (data.messages.isEmpty)
                const AppCard(
                  child: Text(
                    'Vous n’avez pas encore reçu de message.',
                    style: TextStyle(color: mutedColor),
                  ),
                )
              else
                for (final message in data.messages) ...[
                  _MessageCard(message: message),
                  const SizedBox(height: 12),
                ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.notifications_outlined, color: brandColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Notifications (${notifications.length})',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: inkColor,
                      ),
                    ),
                  ),
                ],
              ),
              if (_actionError != null) ...[
                const SizedBox(height: 8),
                ErrorBanner(_actionError!),
              ],
              const SizedBox(height: 12),
              if (notifications.isEmpty)
                const AppCard(
                  child: Text(
                    'Vous n’avez aucune notification.',
                    style: TextStyle(color: mutedColor),
                  ),
                )
              else
                for (final notification in notifications) ...[
                  _NotificationCard(
                    notification: notification,
                    updating: _updatingId == notification.id,
                    anyUpdating: _updatingId != null,
                    onMarkAsRead: () => _markAsRead(notification),
                  ),
                  const SizedBox(height: 12),
                ],
            ]);
          },
        ),
      ),
    );
  }

  Widget _pageList(List<Widget> children) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: children,
      );

  Widget _heading() => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Messages et notifications',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: inkColor,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Retrouvez les prises de contact des organisations et vos nouvelles opportunités.',
            style: TextStyle(color: mutedColor),
          ),
        ],
      );
}

class _MessagesPageData {
  const _MessagesPageData(this.messages, this.notifications);

  final List<ReceivedMessage> messages;
  final List<AppNotification> notifications;
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.message});

  final ReceivedMessage message;

  @override
  Widget build(BuildContext context) => AppCard(
        key: Key('message-card-${message.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const IconBadge(Icons.business_outlined, size: 38),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message.senderOrganisationName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: inkColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              message.content,
              style: const TextStyle(fontSize: 14, color: inkColor),
            ),
            const SizedBox(height: 8),
            Text(
              formatFrenchDate(message.sentAt, includeTime: true),
              style: const TextStyle(fontSize: 12, color: mutedColor),
            ),
          ],
        ),
      );
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.updating,
    required this.anyUpdating,
    required this.onMarkAsRead,
  });

  final AppNotification notification;
  final bool updating;
  final bool anyUpdating;
  final VoidCallback onMarkAsRead;

  @override
  Widget build(BuildContext context) => AppCard(
        key: Key('notification-card-${notification.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.mail_outline, color: brandColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.message,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatFrenchDate(notification.createdAt,
                            includeTime: true),
                        style: const TextStyle(fontSize: 12, color: mutedColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (notification.read)
              const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Lue',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: mutedColor,
                  ),
                ),
              )
            else
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: anyUpdating ? null : onMarkAsRead,
                  icon: updating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.mark_email_read_outlined),
                  label: const Text('Marquer comme lue'),
                ),
              ),
          ],
        ),
      );
}
