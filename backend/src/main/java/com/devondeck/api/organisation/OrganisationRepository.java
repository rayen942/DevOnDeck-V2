package com.devondeck.api.organisation;

import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface OrganisationRepository extends JpaRepository<Organisation, Long> {
    boolean existsByEmailIgnoreCase(String email);

    Optional<Organisation> findByEmailIgnoreCase(String email);
}
