package com.devondeck.api.developer;

public record DeveloperAccountResponse(Long id, String prenom, String nom, String email, Long profileId) {
    public static DeveloperAccountResponse from(Developer developer, Long profileId) {
        return new DeveloperAccountResponse(
                developer.getId(),
                developer.getPrenom(),
                developer.getNom(),
                developer.getEmail(),
                profileId
        );
    }
}
