package com.devondeck.api.joboffer;

import com.devondeck.api.organisation.OrganisationRepository;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Règles métier des offres : normalisation, propriété par organisation
 * et préparation des réponses des parcours organisation/développeur.
 */
@Service
public class JobOfferService {
    private final JobOfferRepository offers;
    private final OrganisationRepository organisations;

    /** Construit le service avec les dépôts nécessaires aux offres et à leur propriétaire. */
    public JobOfferService(
            JobOfferRepository offers,
            OrganisationRepository organisations
    ) {
        this.offers = offers;
        this.organisations = organisations;
    }

    /**
     * US 12 : crée l'offre du propriétaire authentifié après nettoyage des champs
     * et déduplication des compétences.
     */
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

    /** Prépare la liste publique pour développeurs avec le nom de chaque organisation. */
    @Transactional(readOnly = true)
    public List<DeveloperJobOfferResponse> listForDevelopers() {
        List<JobOffer> allOffers = offers.findAllByOrderByCreatedAtDescIdDesc();
        List<Long> organisationIds = allOffers.stream()
                .map(JobOffer::getOrganisationId)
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

    /**
     * Extension US 12/13 : met à jour les champs après vérification que l'offre
     * appartient à l'organisation authentifiée.
     */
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
