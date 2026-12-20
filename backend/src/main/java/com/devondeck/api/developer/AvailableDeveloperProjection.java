package com.devondeck.api.developer;

public record AvailableDeveloperProjection(
        Long developerId,
        Long profileId,
        String prenom,
        String nom,
        String title,
        String city,
        Integer experienceYears
) {
}
