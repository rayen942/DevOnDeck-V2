package com.devondeck.api.joboffer;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.Size;
import java.util.List;

/**
 * Corps validé pour publier ou modifier une offre (US 12 et modification) ;
 * les contraintes conservent les tailles et messages exposés par l'API.
 * Le contrôleur traduit toute contrainte non respectée en réponse 400.
 */
public record CreateJobOfferRequest(
        @NotBlank(message = "Le titre est obligatoire.")
        @Size(max = 160, message = "Le titre ne doit pas dépasser 160 caractères.")
        String title,

        @NotBlank(message = "La description est obligatoire.")
        @Size(max = 5000, message = "La description ne doit pas dépasser 5000 caractères.")
        String description,

        @Size(max = 100, message = "Le secteur ne doit pas dépasser 100 caractères.")
        String secteur,

        @Size(max = 100, message = "La ville ne doit pas dépasser 100 caractères.")
        String ville,

        @NotEmpty(message = "Indiquez au moins une compétence.")
        @Size(max = 30, message = "Vous pouvez indiquer 30 compétences au maximum.")
        List<
                @NotBlank(message = "Une compétence ne peut pas être vide.")
                @Size(max = 50, message = "Une compétence ne doit pas dépasser 50 caractères.")
                String> skills
) {
}
