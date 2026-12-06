package com.devondeck.api.developer;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface ProfileSkillRepository extends JpaRepository<ProfileSkill, Long> {
    List<ProfileSkill> findByProfileId(Long profileId);
    boolean existsByProfileIdAndNameIgnoreCase(Long profileId, String name);
}
