package com.devondeck.api.joboffer;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface JobOfferRepository extends JpaRepository<JobOffer, Long> {
    List<JobOffer> findByOrganisationIdOrderByCreatedAtDescIdDesc(Long organisationId);

    Optional<JobOffer> findByIdAndOrganisationId(Long id, Long organisationId);
}
