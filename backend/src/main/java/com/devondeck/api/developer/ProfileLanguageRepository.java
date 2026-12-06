package com.devondeck.api.developer;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface ProfileLanguageRepository extends JpaRepository<ProfileLanguage, Long> {
    List<ProfileLanguage> findByProfileId(Long profileId);
    void deleteByProfileId(Long profileId);
    long countByProfileId(Long profileId);
}
