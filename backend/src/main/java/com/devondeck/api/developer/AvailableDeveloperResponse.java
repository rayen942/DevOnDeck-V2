package com.devondeck.api.developer;

import java.util.List;

public record AvailableDeveloperResponse(
        Long developerId,
        Long profileId,
        String prenom,
        String nom,
        String title,
        String city,
        Integer experienceYears,
        List<String> languages,
        Integer matchPercent
) {
    public AvailableDeveloperResponse(
            Long developerId,
            Long profileId,
            String prenom,
            String nom,
            String title,
            String city,
            Integer experienceYears,
            List<String> languages
    ) {
        this(developerId, profileId, prenom, nom, title, city, experienceYears, languages, null);
    }
}
