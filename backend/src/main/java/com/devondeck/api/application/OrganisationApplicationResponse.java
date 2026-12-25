package com.devondeck.api.application;

import java.time.LocalDateTime;

public record OrganisationApplicationResponse(
        Long id,
        Long jobOfferId,
        Long developerId,
        String developerFirstName,
        String developerLastName,
        String developerEmail,
        String offer,
        LocalDateTime appliedAt,
        ApplicationStatus status
) {
}
