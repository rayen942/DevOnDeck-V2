package com.devondeck.api.reference;

import java.util.List;

public record ReferenceOptionsResponse(
        List<String> professionalTitles,
        List<String> organisationSectors,
        List<String> tunisianCities,
        List<String> languages,
        List<String> frameworks,
        List<String> libraries,
        List<String> offerSkillSuggestions
) {
}
