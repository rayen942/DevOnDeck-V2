package com.devondeck.api.developer;

import java.util.List;

public record DeveloperMatchResponse(
        Long developerId,
        Long profileId,
        String prenom,
        String nom,
        String title,
        String city,
        Integer experienceYears,
        List<String> languages,
        int matchPercent,
        List<String> matchedSkills,
        List<String> missingSkills
) {
}
