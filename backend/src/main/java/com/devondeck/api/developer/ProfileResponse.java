package com.devondeck.api.developer;

public record ProfileResponse(
        Long id,
        Long userId,
        String title,
        String city,
        String githubUrl,
        String linkedinUrl,
        Integer experienceYears,
        boolean hasCv
) {
    public static ProfileResponse fromEntity(DeveloperProfile profile, boolean hasCv) {
        return new ProfileResponse(
                profile.getId(),
                profile.getUserId(),
                profile.getTitle(),
                profile.getCity(),
                profile.getGithubUrl(),
                profile.getLinkedinUrl(),
                profile.getExperienceYears(),
                hasCv
        );
    }
}
