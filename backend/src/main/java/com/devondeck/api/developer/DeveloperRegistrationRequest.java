package com.devondeck.api.developer;

import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record DeveloperRegistrationRequest(
        @NotBlank(message = "Le prénom est obligatoire.")
        @Size(max = 100, message = "Le prénom ne peut pas dépasser 100 caractères.")
        String prenom,
        @NotBlank(message = "Le nom est obligatoire.")
        @Size(max = 100, message = "Le nom ne peut pas dépasser 100 caractères.")
        String nom,
        @NotBlank(message = "Le titre professionnel est obligatoire.")
        @Size(max = 100, message = "Le titre professionnel ne doit pas dépasser 100 caractères.")
        String title,
        @Size(max = 100, message = "La ville ne doit pas dépasser 100 caractères.")
        String city,
        @NotBlank(message = "L'adresse e-mail est obligatoire.")
        @Email(message = "Saisissez une adresse e-mail valide.")
        @Size(max = 254, message = "L'adresse e-mail ne peut pas dépasser 254 caractères.")
        String email,
        @NotBlank(message = "Le mot de passe est obligatoire.")
        @Size(min = 8, max = 72, message = "Le mot de passe doit contenir entre 8 et 72 caractères.")
        String password,
        @NotNull(message = "Vous devez accepter les conditions pour continuer.")
        @AssertTrue(message = "Vous devez accepter les conditions pour continuer.")
        Boolean terms
) {
}
