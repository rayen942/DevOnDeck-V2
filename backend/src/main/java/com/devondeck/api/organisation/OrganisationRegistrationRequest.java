package com.devondeck.api.organisation;

import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record OrganisationRegistrationRequest(
        @NotBlank(message = "La raison sociale est obligatoire.")
        @Size(max = 200, message = "La raison sociale ne peut pas dépasser 200 caractères.")
        String raisonSociale,
        @NotBlank(message = "Le secteur d’activité est obligatoire.")
        @Size(max = 100, message = "Le secteur ne peut pas dépasser 100 caractères.")
        String secteur,
        @Size(max = 100, message = "La ville ne peut pas dépasser 100 caractères.")
        String ville,
        @Size(max = 255, message = "Le site web ne peut pas dépasser 255 caractères.")
        String siteWeb,
        @NotBlank(message = "L'adresse e-mail est obligatoire.")
        @Email(message = "Saisissez une adresse e-mail valide.")
        @Size(max = 254, message = "L'adresse e-mail ne peut pas dépasser 254 caractères.")
        String email,
        @NotBlank(message = "Le mot de passe est obligatoire.")
        @Size(min = 8, max = 72, message = "Le mot de passe doit contenir entre 8 et 72 caractères.")
        String password,
        @NotBlank(message = "La confirmation du mot de passe est obligatoire.")
        String confirmation,
        @NotNull(message = "Vous devez accepter les conditions pour continuer.")
        @AssertTrue(message = "Vous devez accepter les conditions pour continuer.")
        Boolean terms
) {
    @AssertTrue(message = "Les mots de passe ne correspondent pas.")
    public boolean isPasswordConfirmationValid() {
        return password != null && password.equals(confirmation);
    }
}
