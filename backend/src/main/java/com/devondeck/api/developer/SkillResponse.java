package com.devondeck.api.developer;

public record SkillResponse(Long id, String name, SkillType type) {
    public static SkillResponse fromEntity(ProfileSkill skill) {
        return new SkillResponse(skill.getId(), skill.getName(), skill.getType());
    }
}
