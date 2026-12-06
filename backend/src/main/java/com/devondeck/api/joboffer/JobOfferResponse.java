package com.devondeck.api.joboffer;

import java.time.LocalDateTime;
import java.util.List;

public record JobOfferResponse(
        Long id,
        String title,
        String description,
        String secteur,
        String ville,
        List<String> skills,
        LocalDateTime createdAt
) {
    static JobOfferResponse fromEntity(JobOffer offer) {
        return new JobOfferResponse(
                offer.getId(),
                offer.getTitle(),
                offer.getDescription(),
                offer.getSecteur(),
                offer.getVille(),
                List.copyOf(offer.getSkills()),
                offer.getCreatedAt()
        );
    }
}
