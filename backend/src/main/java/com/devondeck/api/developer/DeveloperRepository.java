package com.devondeck.api.developer;

import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DeveloperRepository extends JpaRepository<Developer, Long> {
    boolean existsByEmail(String email);

    Optional<Developer> findByEmail(String email);
}
