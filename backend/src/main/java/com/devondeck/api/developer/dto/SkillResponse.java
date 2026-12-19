package com.devondeck.api.developer.dto;

import com.devondeck.api.developer.entity.Skill;
import com.devondeck.api.developer.entity.SkillType;

// [US-09 | T2] Compétence renvoyée par l'API du profil
public record SkillResponse(Long id, String name, SkillType type) {
    public static SkillResponse fromEntity(Skill skill) {
        return new SkillResponse(skill.getId(), skill.getName(), skill.getType());
    }
}
