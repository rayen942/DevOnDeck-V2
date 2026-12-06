package com.devondeck.api.auth;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record LoginRequest(
        @NotBlank(message = "L'adresse e-mail est obligatoire.")
        @Email(message = "Saisissez une adresse e-mail valide.")
        @Size(max = 254, message = "L'adresse e-mail ne peut pas dépasser 254 caractères.")
        String email,
        @NotBlank(message = "Le mot de passe est obligatoire.")
        String password
) {
}
