package com.devondeck.api.developer;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface DeveloperRepository extends JpaRepository<Developer, Long> {
    boolean existsByEmail(String email);

    Optional<Developer> findByEmail(String email);

    @Query("""
            SELECT new com.devondeck.api.developer.DeveloperNameProjection(
                d.id,
                d.prenom,
                d.nom
            )
            FROM Developer d
            WHERE d.id IN :ids
            """)
    List<DeveloperNameProjection> findNamesByIds(@Param("ids") Collection<Long> ids);
}
