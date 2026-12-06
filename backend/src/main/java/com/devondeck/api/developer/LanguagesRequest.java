package com.devondeck.api.developer;

import jakarta.validation.constraints.NotNull;
import java.util.List;

public record LanguagesRequest(
        @NotNull(message = "La liste des langages est obligatoire.")
        List<String> languages
) {}
