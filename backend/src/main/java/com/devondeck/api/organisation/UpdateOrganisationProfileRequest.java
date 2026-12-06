package com.devondeck.api.organisation;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record UpdateOrganisationProfileRequest(
        @NotBlank(message = "La raison sociale est obligatoire.")
        @Size(max = 200, message = "La raison sociale ne peut pas dépasser 200 caractères.")
        String raisonSociale,

        @NotBlank(message = "Le secteur d’activité est obligatoire.")
        @Size(max = 100, message = "Le secteur ne peut pas dépasser 100 caractères.")
        String secteur,

        @NotBlank(message = "La ville est obligatoire.")
        @Size(max = 100, message = "La ville ne peut pas dépasser 100 caractères.")
        String ville,

        @Size(max = 255, message = "Le site web ne peut pas dépasser 255 caractères.")
        String siteWeb
) {
}
