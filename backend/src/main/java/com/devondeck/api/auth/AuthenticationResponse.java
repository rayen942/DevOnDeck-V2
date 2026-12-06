package com.devondeck.api.auth;

public record AuthenticationResponse(
        Long id,
        String email,
        String role,
        String token,
        String tokenType,
        long expiresIn
) {
    public static AuthenticationResponse bearer(
            Long id,
            String email,
            String role,
            String token,
            long expiresIn
    ) {
        return new AuthenticationResponse(id, email, role, token, "Bearer", expiresIn);
    }
}
