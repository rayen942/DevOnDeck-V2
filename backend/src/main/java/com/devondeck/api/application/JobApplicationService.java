package com.devondeck.api.application;

import com.devondeck.api.joboffer.JobOffer;
import com.devondeck.api.joboffer.JobOfferRepository;
import com.devondeck.api.organisation.Organisation;
import com.devondeck.api.organisation.OrganisationRepository;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class JobApplicationService {
    private final JobApplicationRepository applications;
    private final JobOfferRepository offers;
    private final OrganisationRepository organisations;
    public JobApplicationService(
            JobApplicationRepository applications,
            JobOfferRepository offers,
            OrganisationRepository organisations
    ) {
        this.applications = applications;
        this.offers = offers;
        this.organisations = organisations;
    }

    @Transactional(readOnly = true)
    public List<ApplicationResponse> listForDeveloper(Long developerId) {
        return applications.findResponsesByDeveloperId(developerId);
    }

    @Transactional(readOnly = true)
    public List<OrganisationApplicationResponse> listForOrganisation(Long organisationId) {
        return applications.findResponsesByOrganisationId(organisationId);
    }

    @Transactional(readOnly = true)
    public long countPendingForOrganisation(Long organisationId) {
        return applications.countPendingByOrganisationId(organisationId);
    }

    @Transactional
    public ApplicationResponse apply(Long developerId, Long jobOfferId) {
        JobOffer offer = offers.findById(jobOfferId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Cette offre est introuvable."));
        if (applications.existsByDeveloperIdAndJobOfferId(developerId, jobOfferId)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Vous avez déjà postulé à cette offre.");
        }

        JobApplication application = applications.save(new JobApplication(developerId, offer.getId()));
        Organisation organisation = organisations.findById(offer.getOrganisationId())
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "L’organisation de cette offre est introuvable."
                ));
        return toResponse(application, organisation, offer);
    }

    @Transactional
    public ApplicationResponse updateStatus(
            Long organisationId,
            Long applicationId,
            ApplicationStatus status
    ) {
        JobApplication application = applications.findById(applicationId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Cette candidature est introuvable."));
        JobOffer offer = offers.findByIdAndOrganisationId(application.getJobOfferId(), organisationId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Cette candidature est introuvable."));
        Organisation organisation = organisations.findById(organisationId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Cette organisation est introuvable."));

        application.updateStatus(status);
        return toResponse(application, organisation, offer);
    }

    private static ApplicationResponse toResponse(
            JobApplication application,
            Organisation organisation,
            JobOffer offer
    ) {
        return new ApplicationResponse(
                application.getId(),
                application.getJobOfferId(),
                organisation.getRaisonSociale(),
                offer.getTitle(),
                application.getAppliedAt(),
                application.getStatus()
        );
    }
}
