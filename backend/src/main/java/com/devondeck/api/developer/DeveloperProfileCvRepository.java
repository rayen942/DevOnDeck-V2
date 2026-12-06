package com.devondeck.api.developer;

import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DeveloperProfileCvRepository extends JpaRepository<DeveloperProfileCv, Long> {
    Optional<DeveloperProfileCv> findByProfileId(Long profileId);

    boolean existsByProfileId(Long profileId);

    void deleteByProfileId(Long profileId);
}
