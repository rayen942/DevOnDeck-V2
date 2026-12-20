package com.devondeck.api.developer;

import java.util.ArrayList;
import java.util.Collection;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * Utilitaire pur de calcul de correspondance entre les compétences requises d'une offre
 * et les compétences d'un développeur.
 *
 * <p>Règle de matching :
 * <ul>
 *   <li>Chaque compétence est normalisée (suppression des espaces superflus et passage en minuscules).</li>
 *   <li>Les doublons sont ignorés côté offre et côté développeur.</li>
 *   <li>La comparaison est exacte après normalisation (aucune correspondance partielle).</li>
 *   <li>{@code matchPercent = Math.round((matchedCount * 100.0) / requiredCount)}, borné entre 0 et 100.</li>
 *   <li>Si l'offre ne contient aucune compétence requise, {@code matchPercent} vaut 0.</li>
 * </ul>
 */
public final class MatchingCalculator {

    private MatchingCalculator() {
    }

    public record MatchingResult(
            int matchPercent,
            List<String> matchedSkills,
            List<String> missingSkills
    ) {
    }

    public static String normalize(String skill) {
        if (skill == null) {
            return "";
        }
        return skill.trim().replaceAll("\\s+", " ").toLowerCase(Locale.ROOT);
    }

    public static MatchingResult compute(
            List<String> requiredSkills,
            Collection<String> developerSkills
    ) {
        Map<String, String> uniqueRequired = new LinkedHashMap<>();
        if (requiredSkills != null) {
            for (String skill : requiredSkills) {
                if (skill == null) {
                    continue;
                }
                String cleanedDisplay = skill.trim().replaceAll("\\s+", " ");
                String normalized = cleanedDisplay.toLowerCase(Locale.ROOT);
                if (!normalized.isEmpty()) {
                    uniqueRequired.putIfAbsent(normalized, cleanedDisplay);
                }
            }
        }

        if (uniqueRequired.isEmpty()) {
            return new MatchingResult(0, List.of(), List.of());
        }

        Set<String> normalizedDeveloperSkills = new LinkedHashSet<>();
        if (developerSkills != null) {
            for (String skill : developerSkills) {
                String normalized = normalize(skill);
                if (!normalized.isEmpty()) {
                    normalizedDeveloperSkills.add(normalized);
                }
            }
        }

        List<String> matchedSkills = new ArrayList<>();
        List<String> missingSkills = new ArrayList<>();

        for (Map.Entry<String, String> entry : uniqueRequired.entrySet()) {
            if (normalizedDeveloperSkills.contains(entry.getKey())) {
                matchedSkills.add(entry.getValue());
            } else {
                missingSkills.add(entry.getValue());
            }
        }

        int matchPercent = (int) Math.round((matchedSkills.size() * 100.0) / uniqueRequired.size());
        matchPercent = Math.max(0, Math.min(100, matchPercent));

        return new MatchingResult(
                matchPercent,
                List.copyOf(matchedSkills),
                List.copyOf(missingSkills)
        );
    }
}
