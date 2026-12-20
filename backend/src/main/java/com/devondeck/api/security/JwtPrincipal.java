package com.devondeck.api.security;

import java.time.Instant;

/** ST-35 à ST-45 : identité authentifiée extraite du jeton pour la requête courante. */
public record JwtPrincipal(Long id, String email, String role, String tokenId, Instant expiresAt) {
}
