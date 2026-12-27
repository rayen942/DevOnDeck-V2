package com.devondeck.api.dashboard;

import com.devondeck.api.joboffer.JobOfferRepository;
import com.devondeck.api.message.MessageRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class OrganizationDashboardService {
    private final JobOfferRepository offers;
    private final MessageRepository messages;

    public OrganizationDashboardService(JobOfferRepository offers, MessageRepository messages) {
        this.offers = offers;
        this.messages = messages;
    }

    @Transactional(readOnly = true)
    public OrganizationDashboardResponse getDashboardStats(Long organisationId) {
        return new OrganizationDashboardResponse(
                offers.countByOrganisationId(organisationId),
                messages.countBySenderOrganisationId(organisationId),
                messages.countDistinctRecipientsBySenderOrganisationId(organisationId)
        );
    }
}
