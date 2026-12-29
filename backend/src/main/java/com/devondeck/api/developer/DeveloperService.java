package com.devondeck.api.developer;

import com.devondeck.api.joboffer.JobOffer;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.stream.Collectors;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class DeveloperService {
    private static final int MAX_PAGE_SIZE = 50;
    private static final int MAX_SEARCH_LENGTH = 100;
    private static final Sort DEFAULT_DEVELOPER_SORT = Sort.by(
            Sort.Order.desc("createdAt"),
            Sort.Order.desc("id")
    );

    private final DeveloperRepository developerRepository;
    private final DeveloperProfileRepository profileRepository;
    private final ProfileLanguageRepository profileLanguageRepository;
    private final MatchingService matchingService;
    private final PasswordEncoder passwordEncoder;

    public DeveloperService(
            DeveloperRepository developerRepository,
            DeveloperProfileRepository profileRepository,
            ProfileLanguageRepository profileLanguageRepository,
            MatchingService matchingService,
            PasswordEncoder passwordEncoder
    ) {
        this.developerRepository = developerRepository;
        this.profileRepository = profileRepository;
        this.profileLanguageRepository = profileLanguageRepository;
        this.matchingService = matchingService;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public Developer register(DeveloperRegistrationRequest request) {
        String email = request.email().trim().toLowerCase(Locale.ROOT);
        if (developerRepository.existsByEmail(email)) {
            throw new EmailAlreadyExistsException();
        }

        if (request.password().getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new InvalidRegistrationException("Le mot de passe ne peut pas dépasser 72 octets.");
        }

        Developer developer = new Developer(
                request.prenom().trim(),
                request.nom().trim(),
                email,
                passwordEncoder.encode(request.password())
        );

        try {
            developer = developerRepository.saveAndFlush(developer);
        } catch (DataIntegrityViolationException exception) {
            throw new EmailAlreadyExistsException();
        }
        profileRepository.save(new DeveloperProfile(
                developer.getId(),
                request.title().trim(),
                request.city() == null || request.city().trim().isEmpty() ? null : request.city().trim()
        ));
        return developer;
    }

    @Transactional(readOnly = true)
    public DeveloperAccountResponse getAccount(Long developerId) {
        Developer developer = developerRepository.findById(developerId)
                .orElseThrow(() -> new DeveloperNotFoundException("Compte développeur introuvable."));
        return toAccountResponse(developer);
    }

    @Transactional
    public DeveloperAccountResponse updateAccount(
            Long developerId,
            UpdateDeveloperAccountRequest request
    ) {
        Developer developer = developerRepository.findById(developerId)
                .orElseThrow(() -> new DeveloperNotFoundException("Compte développeur introuvable."));
        developer.setPrenom(request.prenom().trim());
        developer.setNom(request.nom().trim());
        return toAccountResponse(developerRepository.save(developer));
    }

    @Transactional(readOnly = true)
    public AvailableDevelopersPageResponse searchDevelopers(String q, int page, int size) {
        return searchDevelopers(q, List.of(), List.of(), page, size);
    }

    @Transactional(readOnly = true)
    public AvailableDevelopersPageResponse searchDevelopers(
            String q,
            List<String> languages,
            List<String> frameworks,
            int page,
            int size
    ) {
        return searchDevelopers(q, languages, frameworks, null, null, null, page, size);
    }

    @Transactional(readOnly = true)
    public AvailableDevelopersPageResponse searchDevelopers(
            String q,
            List<String> languages,
            List<String> frameworks,
            Long offerId,
            String sort,
            Long organisationId,
            int page,
            int size
    ) {
        validatePagination(page, size);

        if (q != null && q.length() > MAX_SEARCH_LENGTH) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Le paramètre de recherche ne peut pas dépasser 100 caractères."
            );
        }

        String resolvedSort = resolveSortMode(sort, offerId);
        List<String> keywords = parseKeywords(q);
        List<String> cleanedLanguages = normalizeFilterValues(languages);
        List<String> cleanedFrameworks = normalizeFilterValues(frameworks);

        if (offerId == null && keywords.isEmpty() && cleanedLanguages.isEmpty() && cleanedFrameworks.isEmpty()) {
            return listDevelopers(page, size);
        }

        JobOffer offer = offerId != null ? matchingService.getOwnedOffer(offerId, organisationId) : null;
        Specification<DeveloperProfile> specification = DeveloperProfileSpecifications
                .matchesKeywords(keywords)
                .and(DeveloperProfileSpecifications.hasAllLanguages(cleanedLanguages))
                .and(DeveloperProfileSpecifications.hasAllFrameworks(cleanedFrameworks));

        if (offer != null && "match".equals(resolvedSort)) {
            return searchAndSortByMatch(specification, offer, page, size);
        }

        Pageable pageable = PageRequest.of(page, size, DEFAULT_DEVELOPER_SORT);
        Page<DeveloperProfile> profilePage = profileRepository.findAll(specification, pageable);
        if (profilePage.isEmpty()) {
            return AvailableDevelopersPageResponse.from(profilePage, List.of());
        }

        List<DeveloperProfile> profiles = profilePage.getContent();
        Map<Long, DeveloperNameProjection> namesByUserId = loadNamesByUserId(profiles);
        Map<Long, List<String>> languagesByProfileId = loadLanguagesByProfileIds(
                profiles.stream().map(profile -> profile.getId()).toList()
        );
        Map<Long, Integer> matchPercents = offer != null
                ? matchingService.computeMatchPercentsForProfiles(offer, profiles)
                : Map.of();

        List<AvailableDeveloperResponse> content = profiles.stream()
                .map(profile -> toAvailableDeveloperResponse(
                        profile,
                        namesByUserId.get(profile.getUserId()),
                        languagesByProfileId.getOrDefault(profile.getId(), List.of()),
                        offer != null ? matchPercents.get(profile.getId()) : null
                ))
                .toList();

        return AvailableDevelopersPageResponse.from(profilePage, content);
    }

    private AvailableDevelopersPageResponse searchAndSortByMatch(
            Specification<DeveloperProfile> specification,
            JobOffer offer,
            int page,
            int size
    ) {
        List<DeveloperProfile> allMatchingProfiles = profileRepository
                .findAll(specification, PageRequest.of(0, MatchingService.MAX_MATCHING_PROFILES, DEFAULT_DEVELOPER_SORT))
                .getContent();

        if (allMatchingProfiles.isEmpty()) {
            return new AvailableDevelopersPageResponse(List.of(), page, size, 0, 0, page == 0, true);
        }

        Map<Long, DeveloperNameProjection> namesByUserId = loadNamesByUserId(allMatchingProfiles);
        Map<Long, List<String>> languagesByProfileId = loadLanguagesByProfileIds(
                allMatchingProfiles.stream().map(profile -> profile.getId()).toList()
        );
        Map<Long, Integer> matchPercents = matchingService.computeMatchPercentsForProfiles(offer, allMatchingProfiles);

        List<AvailableDeveloperResponse> sortedAll = allMatchingProfiles.stream()
                .map(profile -> toAvailableDeveloperResponse(
                        profile,
                        namesByUserId.get(profile.getUserId()),
                        languagesByProfileId.getOrDefault(profile.getId(), List.of()),
                        matchPercents.getOrDefault(profile.getId(), 0)
                ))
                .sorted((left, right) -> {
                    Integer leftPercent = left.matchPercent();
                    Integer rightPercent = right.matchPercent();
                    int leftValue = leftPercent != null ? leftPercent : 0;
                    int rightValue = rightPercent != null ? rightPercent : 0;
                    int percentComparison = Integer.compare(rightValue, leftValue);
                    return percentComparison != 0
                            ? percentComparison
                            : Long.compare(left.developerId(), right.developerId());
                })
                .toList();

        long totalElements = sortedAll.size();
        int totalPages = (int) Math.ceil((double) totalElements / size);
        boolean first = page == 0;
        boolean last = totalPages == 0 || page >= totalPages - 1;

        int fromIndex = page * size;
        if (fromIndex >= sortedAll.size()) {
            return new AvailableDevelopersPageResponse(List.of(), page, size, totalElements, totalPages, first, true);
        }
        int toIndex = Math.min(fromIndex + size, sortedAll.size());
        return new AvailableDevelopersPageResponse(
                sortedAll.subList(fromIndex, toIndex),
                page,
                size,
                totalElements,
                totalPages,
                first,
                last
        );
    }

    private String resolveSortMode(String sort, Long offerId) {
        if (sort == null || sort.isBlank()) {
            return offerId != null ? "match" : "default";
        }
        String normalized = sort.trim().toLowerCase(Locale.ROOT);
        if (!"match".equals(normalized) && !"default".equals(normalized)) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Paramètre sort invalide (valeurs acceptées : default, match)."
            );
        }
        if ("match".equals(normalized) && offerId == null) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Le tri par correspondance nécessite un identifiant d'offre (offerId)."
            );
        }
        return normalized;
    }

    private Map<Long, DeveloperNameProjection> loadNamesByUserId(List<DeveloperProfile> profiles) {
        List<Long> userIds = profiles.stream()
                .map(profile -> profile.getUserId())
                .distinct()
                .toList();
        return developerRepository.findNamesByIds(userIds).stream()
                .collect(Collectors.toMap(name -> name.id(), name -> name));
    }

    private AvailableDeveloperResponse toAvailableDeveloperResponse(
            DeveloperProfile profile,
            DeveloperNameProjection name,
            List<String> languages,
            Integer matchPercent
    ) {
        return new AvailableDeveloperResponse(
                profile.getUserId(),
                profile.getId(),
                name != null ? name.prenom() : null,
                name != null ? name.nom() : null,
                profile.getTitle(),
                profile.getCity(),
                profile.getExperienceYears(),
                List.copyOf(languages),
                matchPercent
        );
    }

    @Transactional(readOnly = true)
    public AvailableDevelopersPageResponse listDevelopers(int page, int size) {
        validatePagination(page, size);

        Pageable pageable = PageRequest.of(page, size, DEFAULT_DEVELOPER_SORT);
        Page<AvailableDeveloperProjection> projections = profileRepository.findAvailableDevelopers(pageable);
        if (projections.isEmpty()) {
            return AvailableDevelopersPageResponse.from(projections, List.of());
        }

        List<Long> profileIds = projections.getContent().stream()
                .map(projection -> projection.profileId())
                .toList();

        Map<Long, List<String>> languagesByProfileId = loadLanguagesByProfileIds(profileIds);

        List<AvailableDeveloperResponse> content = projections.getContent().stream()
                .map(projection -> new AvailableDeveloperResponse(
                        projection.developerId(),
                        projection.profileId(),
                        projection.prenom(),
                        projection.nom(),
                        projection.title(),
                        projection.city(),
                        projection.experienceYears(),
                        List.copyOf(languagesByProfileId.getOrDefault(projection.profileId(), List.of()))
                ))
                .toList();

        return AvailableDevelopersPageResponse.from(projections, content);
    }

    private void validatePagination(int page, int size) {
        if (page < 0 || size < 1 || size > MAX_PAGE_SIZE) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Paramètres de pagination invalides."
            );
        }
    }

    private List<String> parseKeywords(String q) {
        if (q == null || q.isBlank()) {
            return List.of();
        }
        return Arrays.stream(q.trim().split("\\s+"))
                .filter(word -> !word.isEmpty())
                .distinct()
                .toList();
    }

    private List<String> normalizeFilterValues(List<String> values) {
        if (values == null || values.isEmpty()) {
            return List.of();
        }
        Map<String, String> unique = new LinkedHashMap<>();
        for (String value : values) {
            if (value == null) {
                continue;
            }
            String trimmed = value.trim();
            if (!trimmed.isEmpty()) {
                unique.putIfAbsent(trimmed.toLowerCase(Locale.ROOT), trimmed);
            }
        }
        return List.copyOf(unique.values());
    }

    private Map<Long, List<String>> loadLanguagesByProfileIds(List<Long> profileIds) {
        Map<Long, List<String>> languagesByProfileId = new LinkedHashMap<>();
        if (profileIds.isEmpty()) {
            return languagesByProfileId;
        }
        for (ProfileLanguageItem item : profileLanguageRepository.findLanguagesByProfileIds(profileIds)) {
            languagesByProfileId
                    .computeIfAbsent(item.profileId(), ignored -> new ArrayList<>())
                    .add(item.language());
        }
        return languagesByProfileId;
    }

    private DeveloperAccountResponse toAccountResponse(Developer developer) {
        Long profileId = profileRepository.findByUserId(developer.getId())
                .map(profile -> profile.getId())
                .orElse(null);
        return DeveloperAccountResponse.from(developer, profileId);
    }
}
