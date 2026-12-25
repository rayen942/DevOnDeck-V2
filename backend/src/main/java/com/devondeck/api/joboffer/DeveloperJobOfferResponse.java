package com.devondeck.api.joboffer;

import java.time.LocalDateTime;
import java.util.List;

public record DeveloperJobOfferResponse(
        Long id,
        String title,
        String description,
        String secteur,
        String ville,
        List<String> skills,
        LocalDateTime createdAt,
        String organisation
) {
}
