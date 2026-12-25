package com.devondeck.api.developer.repository;

import com.devondeck.api.developer.dto.SkillItem;
import com.devondeck.api.developer.entity.Skill;
import java.util.Collection;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

@Repository
// [US-09 | T1] Accès aux compétences associées à un profil
public interface SkillRepository extends JpaRepository<Skill, Long> {
    List<Skill> findByProfileId(Long profileId);
    boolean existsByProfileIdAndNameIgnoreCase(Long profileId, String name);
    long countByProfileId(Long profileId);

    @Query("""
            SELECT new com.devondeck.api.developer.dto.SkillItem(
                ps.profile.id,
                ps.name
            )
            FROM Skill ps
            WHERE ps.profile.id IN :profileIds
            ORDER BY ps.id ASC
            """)
    List<SkillItem> findSkillNamesByProfileIds(@Param("profileIds") Collection<Long> profileIds);
}
