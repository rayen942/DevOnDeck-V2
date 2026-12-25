package com.devondeck.api.message;

import com.devondeck.api.developer.DeveloperRepository;
import com.devondeck.api.organisation.OrganisationRepository;
import com.devondeck.api.notification.NotificationService;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class MessageService {
    private final MessageRepository messages;
    private final OrganisationRepository organisations;
    private final DeveloperRepository developers;
    private final NotificationService notifications;

    public MessageService(
            MessageRepository messages,
            OrganisationRepository organisations,
            DeveloperRepository developers,
            NotificationService notifications
    ) {
        this.messages = messages;
        this.organisations = organisations;
        this.developers = developers;
        this.notifications = notifications;
    }

    @Transactional
    public MessageResponse sendMessage(Long organisationId, SendMessageRequest request) {
        var organisation = organisations.findById(organisationId)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Organisation introuvable."
                ));
        if (!developers.existsById(request.recipientDeveloperId())) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Candidat introuvable.");
        }

        Message message = messages.save(new Message(
                organisationId,
                request.recipientDeveloperId(),
                request.content().trim()
        ));
        notifications.createForMessage(message.getRecipientDeveloperId(), organisation.getRaisonSociale());
        return MessageResponse.from(message);
    }

    @Transactional(readOnly = true)
    public List<ReceivedMessageResponse> listReceivedMessages(Long developerId) {
        List<Message> receivedMessages =
                messages.findByRecipientDeveloperIdOrderBySentAtDescIdDesc(developerId);
        Map<Long, String> organisationNames = organisations.findAllById(
                        receivedMessages.stream().map(Message::getSenderOrganisationId).distinct().toList()
                ).stream()
                .collect(Collectors.toMap(
                        organisation -> organisation.getId(),
                        organisation -> organisation.getRaisonSociale()
                ));

        return receivedMessages.stream()
                .map(message -> new ReceivedMessageResponse(
                        message.getId(),
                        message.getSenderOrganisationId(),
                        organisationNames.get(message.getSenderOrganisationId()),
                        message.getContent(),
                        message.getSentAt(),
                        message.isRead()
                ))
                .toList();
    }

    @Transactional
    public MessageResponse markAsRead(Long developerId, Long messageId) {
        Message message = messages.findByIdAndRecipientDeveloperId(messageId, developerId)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Message introuvable."
                ));
        message.markAsRead();
        return MessageResponse.from(message);
    }
}
