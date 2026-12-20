package com.devondeck.api.developer.repository;

import com.devondeck.api.developer.dto.LanguageItem;
import com.devondeck.api.developer.entity.Language;
import java.util.Collection;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

@Repository
// [US-08 | T1] Accès aux langages associés à un profil
public interface LanguageRepository extends JpaRepository<Language, Long> {
    List<Language> findByProfileId(Long profileId);
    void deleteByProfileId(Long profileId);
    long countByProfileId(Long profileId);

    @Query("""
            SELECT new com.devondeck.api.developer.dto.LanguageItem(
                pl.profile.id,
                pl.name
            )
            FROM Language pl
            WHERE pl.profile.id IN :profileIds
            ORDER BY pl.id ASC
            """)
    List<LanguageItem> findLanguagesByProfileIds(@Param("profileIds") Collection<Long> profileIds);
}
