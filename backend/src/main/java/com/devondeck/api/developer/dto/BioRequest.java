package com.devondeck.api.developer.dto;

import jakarta.validation.constraints.Size;

// [US-10 | T2] Biographie reçue par l'API, limitée à 500 caractères
public record BioRequest(
        @Size(max = 500, message = "La biographie ne doit pas dépasser 500 caractères.")
        String bio
) {}
