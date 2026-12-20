package com.devondeck.api.security;

import java.time.Instant;
import org.springframework.data.jpa.repository.JpaRepository;

// ST-46 à ST-52 : supprime les jetons révoqués dont la durée de validité est terminée.
public interface RevokedTokenRepository extends JpaRepository<RevokedToken, String> {
    long deleteByExpiresAtBefore(Instant instant);
}
