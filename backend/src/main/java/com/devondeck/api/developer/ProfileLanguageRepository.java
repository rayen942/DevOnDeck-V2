package com.devondeck.api.developer;

import java.util.Collection;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

@Repository
public interface ProfileLanguageRepository extends JpaRepository<ProfileLanguage, Long> {
    List<ProfileLanguage> findByProfileId(Long profileId);
    void deleteByProfileId(Long profileId);
    long countByProfileId(Long profileId);

    @Query("""
            SELECT new com.devondeck.api.developer.ProfileLanguageItem(
                pl.profile.id,
                pl.language
            )
            FROM ProfileLanguage pl
            WHERE pl.profile.id IN :profileIds
            ORDER BY pl.id ASC
            """)
    List<ProfileLanguageItem> findLanguagesByProfileIds(@Param("profileIds") Collection<Long> profileIds);
}
