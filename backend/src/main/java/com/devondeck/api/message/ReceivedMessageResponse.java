package com.devondeck.api.message;

import java.time.LocalDateTime;

public record ReceivedMessageResponse(
        Long id,
        Long senderOrganisationId,
        String senderOrganisationName,
        String content,
        LocalDateTime sentAt,
        boolean read
) {
}
