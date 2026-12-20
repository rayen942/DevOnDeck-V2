package com.devondeck.api.joboffer;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

/** Requêtes de persistance des offres, filtrées par organisation quand nécessaire. */
public interface JobOfferRepository extends JpaRepository<JobOffer, Long> {
    /** Filtre par propriétaire et trie ses annonces de la plus récente à la plus ancienne. */
    List<JobOffer> findByOrganisationIdOrderByCreatedAtDescIdDesc(Long organisationId);

    /** Trie toutes les annonces pour le parcours de consultation développeur. */
    List<JobOffer> findAllByOrderByCreatedAtDescIdDesc();

    /** Recherche une offre en vérifiant simultanément son propriétaire. */
    Optional<JobOffer> findByIdAndOrganisationId(Long id, Long organisationId);

    /** Compte les offres détenues par une organisation. */
    long countByOrganisationId(Long organisationId);
}
