package com.devondeck.api.message;

import java.time.LocalDateTime;

public record MessageResponse(
        Long id,
        Long senderOrganisationId,
        Long recipientDeveloperId,
        String content,
        LocalDateTime sentAt,
        boolean read
) {
    public static MessageResponse from(Message message) {
        return new MessageResponse(
                message.getId(),
                message.getSenderOrganisationId(),
                message.getRecipientDeveloperId(),
                message.getContent(),
                message.getSentAt(),
                message.isRead()
        );
    }
}
