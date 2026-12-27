package com.devondeck.api.developer;

import jakarta.validation.constraints.Size;

public record BioRequest(
        @Size(max = 500, message = "La biographie ne doit pas dépasser 500 caractères.")
        String bio
) {}
