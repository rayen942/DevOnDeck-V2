package com.devondeck.api.developer;

import jakarta.persistence.criteria.Predicate;
import jakarta.persistence.criteria.Root;
import jakarta.persistence.criteria.Subquery;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import org.springframework.data.jpa.domain.Specification;

public final class DeveloperProfileSpecifications {

    private DeveloperProfileSpecifications() {
    }

    public static Specification<DeveloperProfile> matchesKeywords(List<String> keywords) {
        return (root, query, cb) -> {
            if (keywords == null || keywords.isEmpty()) {
                return cb.conjunction();
            }

            List<Predicate> keywordPredicates = new ArrayList<>();
            for (String keyword : keywords) {
                String pattern = "%" + escapeLikePattern(keyword.toLowerCase(Locale.ROOT)) + "%";

                Subquery<Long> languageSubquery = query.subquery(Long.class);
                Root<ProfileLanguage> languageRoot = languageSubquery.from(ProfileLanguage.class);
                languageSubquery.select(cb.literal(1L))
                        .where(
                                cb.equal(languageRoot.get("profile").get("id"), root.get("id")),
                                cb.like(cb.lower(languageRoot.get("language")), pattern, '\\')
                        );

                Subquery<Long> skillSubquery = query.subquery(Long.class);
                Root<ProfileSkill> skillRoot = skillSubquery.from(ProfileSkill.class);
                skillSubquery.select(cb.literal(1L))
                        .where(
                                cb.equal(skillRoot.get("profile").get("id"), root.get("id")),
                                cb.like(cb.lower(skillRoot.get("name")), pattern, '\\')
                        );

                keywordPredicates.add(cb.or(cb.exists(languageSubquery), cb.exists(skillSubquery)));
            }

            return cb.and(keywordPredicates.toArray(Predicate[]::new));
        };
    }

    public static Specification<DeveloperProfile> hasAllLanguages(List<String> languages) {
        return (root, query, cb) -> {
            if (languages == null || languages.isEmpty()) {
                return cb.conjunction();
            }

            List<Predicate> predicates = new ArrayList<>();
            for (String language : languages) {
                Subquery<Long> subquery = query.subquery(Long.class);
                Root<ProfileLanguage> languageRoot = subquery.from(ProfileLanguage.class);
                subquery.select(cb.literal(1L))
                        .where(
                                cb.equal(languageRoot.get("profile").get("id"), root.get("id")),
                                cb.equal(cb.lower(languageRoot.get("language")), language.toLowerCase(Locale.ROOT))
                        );
                predicates.add(cb.exists(subquery));
            }
            return cb.and(predicates.toArray(Predicate[]::new));
        };
    }

    public static Specification<DeveloperProfile> hasAllFrameworks(List<String> frameworks) {
        return (root, query, cb) -> {
            if (frameworks == null || frameworks.isEmpty()) {
                return cb.conjunction();
            }

            List<Predicate> predicates = new ArrayList<>();
            for (String framework : frameworks) {
                Subquery<Long> subquery = query.subquery(Long.class);
                Root<ProfileSkill> skillRoot = subquery.from(ProfileSkill.class);
                subquery.select(cb.literal(1L))
                        .where(
                                cb.equal(skillRoot.get("profile").get("id"), root.get("id")),
                                cb.equal(cb.lower(skillRoot.get("name")), framework.toLowerCase(Locale.ROOT)),
                                skillRoot.get("type").in(SkillType.FRAMEWORK, SkillType.BIBLIOTHEQUE)
                        );
                predicates.add(cb.exists(subquery));
            }
            return cb.and(predicates.toArray(Predicate[]::new));
        };
    }

    private static String escapeLikePattern(String value) {
        return value
                .replace("\\", "\\\\")
                .replace("%", "\\%")
                .replace("_", "\\_");
    }
}
