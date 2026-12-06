package com.devondeck.api.organisation;

public record OrganisationRegistrationResponse(
        Long id,
        String raisonSociale,
        String email,
        String role
) {
    public static OrganisationRegistrationResponse from(Organisation organisation) {
        return new OrganisationRegistrationResponse(
                organisation.getId(),
                organisation.getRaisonSociale(),
                organisation.getEmail(),
                "ORGANISATION"
        );
    }
}
