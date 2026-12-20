package com.devondeck.api.joboffer;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class JobOfferService {
    private final JobOfferRepository offers;

    public JobOfferService(JobOfferRepository offers) {
        this.offers = offers;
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

    /**
     * US 13 : demande au repository les seules offres de l'organisation connectée
     * et conserve l'ordre du plus récent au plus ancien.
     */
    @Transactional(readOnly = true)
    public List<JobOfferResponse> listForOrganisation(Long organisationId) {
        return offers.findByOrganisationIdOrderByCreatedAtDescIdDesc(organisationId).stream()
                .map(JobOfferResponse::fromEntity)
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

    /**
     * US 14 : vérifie la propriété avant suppression ; une offre tierce est
     * traitée comme introuvable pour ne pas révéler son existence.
     */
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
