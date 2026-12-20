package com.devondeck.api.security;

import java.time.Instant;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class TokenRevocationService {
    private final RevokedTokenRepository revokedTokens;

    public TokenRevocationService(RevokedTokenRepository revokedTokens) {
        this.revokedTokens = revokedTokens;
    }

    // ST-46 à ST-52 : inscrit le jeton déconnecté jusqu’à son expiration.
    @Transactional
    public void revoke(String tokenId, Instant expiresAt) {
        revokedTokens.save(new RevokedToken(tokenId, expiresAt));
    }

    // ST-46 à ST-52 : permet au filtre de refuser un jeton révoqué.
    @Transactional(readOnly = true)
    public boolean isRevoked(String tokenId) {
        if (tokenId == null || tokenId.isBlank()) {
            return false;
        }
        return revokedTokens.existsById(tokenId);
    }

    // ST-46 à ST-52 : purge périodiquement les révocations déjà expirées.
    @Scheduled(fixedRateString = "${app.jwt.revocation-cleanup-ms:3600000}")
    @Transactional
    public void removeExpiredRevocations() {
        revokedTokens.deleteByExpiresAtBefore(Instant.now());
    }
}
