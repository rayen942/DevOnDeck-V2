package com.devondeck.api.joboffer;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

/** Requêtes de persistance des offres, filtrées par organisation quand nécessaire. */
public interface JobOfferRepository extends JpaRepository<JobOffer, Long> {
    /** Filtre par propriétaire et trie ses annonces de la plus récente à la plus ancienne. */
    List<JobOffer> findByOrganisationIdOrderByCreatedAtDescIdDesc(Long organisationId);

    Optional<JobOffer> findByIdAndOrganisationId(Long id, Long organisationId);
}
