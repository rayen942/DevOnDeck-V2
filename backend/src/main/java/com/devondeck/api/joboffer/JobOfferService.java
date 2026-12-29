package com.devondeck.api.joboffer;

import com.devondeck.api.organisation.OrganisationRepository;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class JobOfferService {
    private final JobOfferRepository offers;
    private final OrganisationRepository organisations;

    public JobOfferService(
            JobOfferRepository offers,
            OrganisationRepository organisations
    ) {
        this.offers = offers;
        this.organisations = organisations;
    }

    /** US-12 : publier une offre. */
    @Transactional
    public JobOfferResponse create(Long organisationId, CreateJobOfferRequest request) {
        JobOffer offer = offers.save(new JobOffer(
                organisationId,
                request.title().trim(),
                request.description().trim(),
                cleanOptionalSector(request.secteur()),
                cleanOptionalCity(request.ville()),
                normalizeSkills(request.skills())
        ));
        return JobOfferResponse.fromEntity(offer);
    }

    /** US-13 : lister les offres de l'organisation, les plus récentes d'abord. */
    @Transactional(readOnly = true)
    public List<JobOfferResponse> listForOrganisation(Long organisationId) {
        return offers.findByOrganisationIdOrderByCreatedAtDescIdDesc(organisationId).stream()
                .map(JobOfferResponse::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<DeveloperJobOfferResponse> listForDevelopers() {
        List<JobOffer> allOffers = offers.findAllByOrderByCreatedAtDescIdDesc();
        List<Long> organisationIds = allOffers.stream()
                .map(offer -> offer.getOrganisationId())
                .distinct()
                .toList();
        Map<Long, String> organisationNames = new HashMap<>();
        for (var organisation : organisations.findAllById(organisationIds)) {
            organisationNames.put(organisation.getId(), organisation.getRaisonSociale());
        }

        return allOffers.stream()
                .map(offer -> {
                    String organisationName = organisationNames.get(offer.getOrganisationId());
                    if (organisationName == null) {
                        throw new IllegalStateException(
                                "L'organisation de l'offre " + offer.getId() + " est introuvable."
                        );
                    }
                    return new DeveloperJobOfferResponse(
                            offer.getId(),
                            offer.getTitle(),
                            offer.getDescription(),
                            offer.getSecteur(),
                            offer.getVille(),
                            List.copyOf(offer.getSkills()),
                            offer.getCreatedAt(),
                            organisationName
                    );
                })
                .toList();
    }

    /** Met à jour une offre appartenant à l'organisation authentifiée. */
    @Transactional
    public JobOfferResponse update(Long organisationId, Long offerId, CreateJobOfferRequest request) {
        JobOffer offer = offers.findByIdAndOrganisationId(offerId, organisationId)
                .orElseThrow(() -> new JobOfferNotFoundException("Cette offre est introuvable."));
        offer.updateDetails(
                request.title().trim(),
                request.description().trim(),
                cleanOptionalSector(request.secteur()),
                cleanOptionalCity(request.ville()),
                normalizeSkills(request.skills())
        );
        return JobOfferResponse.fromEntity(offer);
    }

    /** US-14 : supprimer une offre. Une offre d'une autre organisation est traitée comme introuvable. */
    @Transactional
    public void delete(Long organisationId, Long offerId) {
        JobOffer offer = offers.findByIdAndOrganisationId(offerId, organisationId)
                .orElseThrow(() -> new JobOfferNotFoundException("Cette offre est introuvable."));
        offers.delete(offer);
    }

    /** Supprime les espaces superflus et les doublons (sans tenir compte de la casse). */
    private static List<String> normalizeSkills(List<String> skills) {
        Map<String, String> unique = new LinkedHashMap<>();
        for (String skill : skills) {
            String cleaned = skill.trim().replaceAll("\\s+", " ");
            unique.putIfAbsent(cleaned.toLowerCase(Locale.ROOT), cleaned);
        }
        return List.copyOf(unique.values());
    }

    private static String cleanOptionalSector(String sector) {
        return sector == null || sector.isBlank() ? null : sector.trim();
    }

    private static String cleanOptionalCity(String city) {
        return city == null || city.isBlank() ? null : city.trim();
    }
}
