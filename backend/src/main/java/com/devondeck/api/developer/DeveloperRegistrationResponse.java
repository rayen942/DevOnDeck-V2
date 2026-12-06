package com.devondeck.api.developer;

public record DeveloperRegistrationResponse(
        Long id,
        String prenom,
        String nom,
        String email,
        String role
) {
    public static DeveloperRegistrationResponse from(Developer developer) {
        return new DeveloperRegistrationResponse(
                developer.getId(),
                developer.getPrenom(),
                developer.getNom(),
                developer.getEmail(),
                "DEVELOPPEUR"
        );
    }
}
