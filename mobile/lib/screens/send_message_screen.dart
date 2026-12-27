import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../core/api_client.dart';
import '../developers/developer_directory_service.dart';
import '../messages/message_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';

class SendMessageScreen extends StatefulWidget {
  const SendMessageScreen({
    super.key,
    required this.deps,
    required this.developer,
  });

  final AppDependencies deps;
  final AvailableDeveloper developer;

  @override
  State<SendMessageScreen> createState() => _SendMessageScreenState();
}

class _SendMessageScreenState extends State<SendMessageScreen> {
  final _controller = TextEditingController();
  bool _sending = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending || _sent) return;
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _error = 'Le message ne peut pas être vide.');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.deps.messageService.sendMessage(
        recipientDeveloperId: widget.developer.developerId,
        content: trimmed,
      );
      if (!mounted) return;
      setState(() {
        _sent = true;
        _sending = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _sending = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Votre message n’a pas pu être envoyé.';
        _sending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(title: const Text('Contacter le candidat')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const IconBadge(Icons.person_outline, size: 44),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.developer.fullName,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: inkColor,
                              ),
                            ),
                            Text(
                              widget.developer.title,
                              style: const TextStyle(fontSize: 14, color: mutedColor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (_sent) ...[
                    const Icon(Icons.check_circle_outline, color: Color(0xFF16A34A), size: 48),
                    const SizedBox(height: 12),
                    const Text(
                      'Votre message a bien été envoyé au candidat.',
                      key: Key('message-success'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF15803D),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton(
                      key: const Key('message-close'),
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Retour'),
                    ),
                  ] else ...[
                    FieldShell(
                      label: 'Votre message',
                      child: TextField(
                        key: const Key('message-content'),
                        controller: _controller,
                        enabled: !_sending,
                        maxLength: MessageService.maxMessageLength,
                        maxLines: 6,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Présentez le poste et proposez un échange...',
                          alignLabelWithHint: true,
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      ErrorBanner(_error!),
                    ],
                    const SizedBox(height: 16),
                    SubmitButton(
                      key: const Key('message-send'),
                      label: 'Envoyer',
                      loadingLabel: 'Envoi…',
                      loading: _sending,
                      onPressed: _send,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
