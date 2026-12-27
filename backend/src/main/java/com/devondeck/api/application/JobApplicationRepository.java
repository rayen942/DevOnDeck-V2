package com.devondeck.api.application;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface JobApplicationRepository extends JpaRepository<JobApplication, Long> {
    boolean existsByDeveloperIdAndJobOfferId(Long developerId, Long jobOfferId);

    @Query("""
            select new com.devondeck.api.application.ApplicationResponse(
                application.id,
                application.jobOfferId,
                organisation.raisonSociale,
                offer.title,
                application.appliedAt,
                application.status
            )
            from JobApplication application, JobOffer offer, Organisation organisation
            where application.developerId = :developerId
              and offer.id = application.jobOfferId
              and organisation.id = offer.organisationId
            order by application.appliedAt desc, application.id desc
            """)
    List<ApplicationResponse> findResponsesByDeveloperId(@Param("developerId") Long developerId);

    @Query("""
            select new com.devondeck.api.application.OrganisationApplicationResponse(
                application.id,
                application.jobOfferId,
                developer.id,
                developer.prenom,
                developer.nom,
                developer.email,
                offer.title,
                application.appliedAt,
                application.status
            )
            from JobApplication application, JobOffer offer, Developer developer
            where offer.id = application.jobOfferId
              and developer.id = application.developerId
              and offer.organisationId = :organisationId
            order by application.appliedAt desc, application.id desc
            """)
    List<OrganisationApplicationResponse> findResponsesByOrganisationId(
            @Param("organisationId") Long organisationId
    );

    @Query("""
            select count(application)
            from JobApplication application, JobOffer offer
            where offer.id = application.jobOfferId
              and offer.organisationId = :organisationId
              and application.status = com.devondeck.api.application.ApplicationStatus.PENDING
            """)
    long countPendingByOrganisationId(@Param("organisationId") Long organisationId);

    Optional<JobApplication> findById(Long id);
}
