package com.devondeck.api.developer;

import java.util.Optional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

@Repository
public interface DeveloperProfileRepository
        extends JpaRepository<DeveloperProfile, Long>, JpaSpecificationExecutor<DeveloperProfile> {
    Optional<DeveloperProfile> findByUserId(Long userId);
    boolean existsByUserId(Long userId);

    @Query(
            value = """
                    SELECT new com.devondeck.api.developer.AvailableDeveloperProjection(
                        d.id,
                        p.id,
                        d.prenom,
                        d.nom,
                        p.title,
                        p.city,
                        p.experienceYears
                    )
                    FROM DeveloperProfile p
                    JOIN Developer d ON d.id = p.userId
                    """,
            countQuery = """
                    SELECT COUNT(p.id)
                    FROM DeveloperProfile p
                    JOIN Developer d ON d.id = p.userId
                    """
    )
    Page<AvailableDeveloperProjection> findAvailableDevelopers(Pageable pageable);
}
