package com.devondeck.api.joboffer;

import java.time.LocalDateTime;
import java.util.List;

/** Vue d'une offre affichée aux développeurs, incluant le nom de l'organisation. */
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
