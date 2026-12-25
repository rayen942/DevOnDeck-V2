package com.devondeck.api.dashboard;

import com.devondeck.api.application.JobApplicationRepository;
import com.devondeck.api.joboffer.JobOfferRepository;
import com.devondeck.api.message.MessageRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class OrganizationDashboardService {
    private final JobOfferRepository offers;
    private final MessageRepository messages;
    private final JobApplicationRepository applications;

    public OrganizationDashboardService(
            JobOfferRepository offers,
            MessageRepository messages,
            JobApplicationRepository applications
    ) {
        this.offers = offers;
        this.messages = messages;
        this.applications = applications;
    }

    @Transactional(readOnly = true)
    public OrganizationDashboardResponse getDashboardStats(Long organisationId) {
        return new OrganizationDashboardResponse(
                offers.countByOrganisationId(organisationId),
                applications.countByOrganisationId(organisationId),
                messages.countBySenderOrganisationId(organisationId),
                messages.countDistinctRecipientsBySenderOrganisationId(organisationId)
        );
    }
}
