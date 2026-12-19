package com.devondeck.api.developer.dto;

import com.devondeck.api.developer.entity.SkillType;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

// [US-09 | T2] Données validées à l'ajout d'une compétence
public record AddSkillRequest(
        @NotBlank(message = "Le nom de la compétence est obligatoire.")
        @Size(max = 100, message = "Le nom de la compétence ne doit pas dépasser 100 caractères.")
        String name,

        @NotNull(message = "Le type de la compétence est obligatoire.")
        SkillType type
) {}
