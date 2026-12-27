package com.devondeck.api.developer;

import java.util.Collection;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

@Repository
public interface ProfileSkillRepository extends JpaRepository<ProfileSkill, Long> {
    List<ProfileSkill> findByProfileId(Long profileId);
    long countByProfileId(Long profileId);
    boolean existsByProfileIdAndNameIgnoreCase(Long profileId, String name);

    @Query("""
            SELECT new com.devondeck.api.developer.ProfileSkillItem(
                ps.profile.id,
                ps.name
            )
            FROM ProfileSkill ps
            WHERE ps.profile.id IN :profileIds
            ORDER BY ps.id ASC
            """)
    List<ProfileSkillItem> findSkillNamesByProfileIds(@Param("profileIds") Collection<Long> profileIds);
}
