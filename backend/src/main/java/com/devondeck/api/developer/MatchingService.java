package com.devondeck.api.developer;

import com.devondeck.api.developer.dto.LanguageItem;
import com.devondeck.api.developer.dto.SkillItem;
import com.devondeck.api.developer.repository.SkillRepository;
import com.devondeck.api.developer.repository.LanguageRepository;
import com.devondeck.api.joboffer.JobOffer;
import com.devondeck.api.joboffer.JobOfferRepository;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class MatchingService {
    /** Limite maximale de profils chargés en mémoire pour le calcul et le tri de correspondance. */
    public static final int MAX_MATCHING_PROFILES = 1000;
    private static final int MAX_PAGE_SIZE = 50;
    private static final Sort DEFAULT_PROFILE_SORT = Sort.by(
            Sort.Order.desc("createdAt"),
            Sort.Order.desc("id")
    );

    private final JobOfferRepository jobOfferRepository;
    private final DeveloperProfileRepository profileRepository;
    private final DeveloperRepository developerRepository;
    private final LanguageRepository profileLanguageRepository;
    private final SkillRepository profileSkillRepository;

    public MatchingService(
            JobOfferRepository jobOfferRepository,
            DeveloperProfileRepository profileRepository,
            DeveloperRepository developerRepository,
            LanguageRepository profileLanguageRepository,
            SkillRepository profileSkillRepository
    ) {
        this.jobOfferRepository = jobOfferRepository;
        this.profileRepository = profileRepository;
        this.developerRepository = developerRepository;
        this.profileLanguageRepository = profileLanguageRepository;
        this.profileSkillRepository = profileSkillRepository;
    }

    @Transactional(readOnly = true)
    public JobOffer getOwnedOffer(Long offerId, Long organisationId) {
        JobOffer offer = jobOfferRepository.findById(offerId)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Cette offre est introuvable."
                ));
        if (!offer.getOrganisationId().equals(organisationId)) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "Vous n'avez pas accès à cette offre."
            );
        }
        return offer;
    }

    @Transactional(readOnly = true)
    public DeveloperMatchesPageResponse matchOfferDevelopers(
            Long offerId,
            Long organisationId,
            int page,
            int size
    ) {
        if (page < 0 || size < 1 || size > MAX_PAGE_SIZE) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Paramètres de pagination invalides."
            );
        }

        JobOffer offer = getOwnedOffer(offerId, organisationId);
        List<DeveloperProfile> profiles = profileRepository
                .findAll(PageRequest.of(0, MAX_MATCHING_PROFILES, DEFAULT_PROFILE_SORT))
                .getContent();

        if (profiles.isEmpty()) {
            return DeveloperMatchesPageResponse.of(List.of(), page, size, 0);
        }

        Map<Long, DeveloperNameProjection> namesByUserId = loadNamesByUserId(profiles);
        Map<Long, List<String>> languagesByProfileId = loadLanguagesByProfileId(profiles);
        Map<Long, List<String>> skillsByProfileId = loadSkillsByProfileId(profiles);

        List<DeveloperMatchResponse> allMatches = profiles.stream()
                .map(profile -> {
                    List<String> languages = languagesByProfileId.getOrDefault(profile.getId(), List.of());
                    List<String> skills = skillsByProfileId.getOrDefault(profile.getId(), List.of());

                    List<String> allDeveloperSkills = new ArrayList<>(languages.size() + skills.size());
                    allDeveloperSkills.addAll(languages);
                    allDeveloperSkills.addAll(skills);

                    MatchingCalculator.MatchingResult result = MatchingCalculator.compute(
                            offer.getSkills(),
                            allDeveloperSkills
                    );
                    DeveloperNameProjection name = namesByUserId.get(profile.getUserId());
                    return new DeveloperMatchResponse(
                            profile.getUserId(),
                            profile.getId(),
                            name != null ? name.prenom() : null,
                            name != null ? name.nom() : null,
                            profile.getTitle(),
                            profile.getCity(),
                            profile.getExperienceYears(),
                            List.copyOf(languages),
                            result.matchPercent(),
                            result.matchedSkills(),
                            result.missingSkills()
                    );
                })
                .sorted(Comparator
                        .comparingInt(DeveloperMatchResponse::matchPercent).reversed()
                        .thenComparing(DeveloperMatchResponse::developerId))
                .toList();

        int fromIndex = page * size;
        if (fromIndex >= allMatches.size()) {
            return DeveloperMatchesPageResponse.of(List.of(), page, size, allMatches.size());
        }
        int toIndex = Math.min(fromIndex + size, allMatches.size());
        return DeveloperMatchesPageResponse.of(
                allMatches.subList(fromIndex, toIndex),
                page,
                size,
                allMatches.size()
        );
    }

    public Map<Long, Integer> computeMatchPercentsForProfiles(
            JobOffer offer,
            List<DeveloperProfile> profiles
    ) {
        if (profiles.isEmpty()) {
            return Map.of();
        }
        Map<Long, List<String>> languagesByProfileId = loadLanguagesByProfileId(profiles);
        Map<Long, List<String>> skillsByProfileId = loadSkillsByProfileId(profiles);

        Map<Long, Integer> percentsByProfileId = new LinkedHashMap<>();
        for (DeveloperProfile profile : profiles) {
            List<String> languages = languagesByProfileId.getOrDefault(profile.getId(), List.of());
            List<String> skills = skillsByProfileId.getOrDefault(profile.getId(), List.of());
            List<String> allDeveloperSkills = new ArrayList<>(languages.size() + skills.size());
            allDeveloperSkills.addAll(languages);
            allDeveloperSkills.addAll(skills);
            percentsByProfileId.put(
                    profile.getId(),
                    MatchingCalculator.compute(offer.getSkills(), allDeveloperSkills).matchPercent()
            );
        }
        return percentsByProfileId;
    }

    private Map<Long, DeveloperNameProjection> loadNamesByUserId(List<DeveloperProfile> profiles) {
        List<Long> userIds = profiles.stream()
                .map(DeveloperProfile::getUserId)
                .distinct()
                .toList();
        return developerRepository.findNamesByIds(userIds).stream()
                .collect(Collectors.toMap(DeveloperNameProjection::id, Function.identity()));
    }

    private Map<Long, List<String>> loadLanguagesByProfileId(List<DeveloperProfile> profiles) {
        List<Long> profileIds = profiles.stream().map(DeveloperProfile::getId).toList();
        Map<Long, List<String>> result = new LinkedHashMap<>();
        for (LanguageItem item : profileLanguageRepository.findLanguagesByProfileIds(profileIds)) {
            result.computeIfAbsent(item.profileId(), ignored -> new ArrayList<>()).add(item.language());
        }
        return result;
    }

    private Map<Long, List<String>> loadSkillsByProfileId(List<DeveloperProfile> profiles) {
        List<Long> profileIds = profiles.stream().map(DeveloperProfile::getId).toList();
        Map<Long, List<String>> result = new LinkedHashMap<>();
        for (SkillItem item : profileSkillRepository.findSkillNamesByProfileIds(profileIds)) {
            result.computeIfAbsent(item.profileId(), ignored -> new ArrayList<>()).add(item.name());
        }
        return result;
    }
}
