package com.devondeck.api.auth;

public record AuthenticatedUserResponse(String email, String role) {
}
