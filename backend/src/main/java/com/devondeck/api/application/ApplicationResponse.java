package com.devondeck.api.application;

import java.time.LocalDateTime;

public record ApplicationResponse(
        Long id,
        Long jobOfferId,
        String organisation,
        String offer,
        LocalDateTime appliedAt,
        ApplicationStatus status
) {
}
