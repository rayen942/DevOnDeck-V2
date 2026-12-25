package com.devondeck.api.dashboard;

public record OrganizationDashboardResponse(
        long publishedOffers,
        long applicationsReceived,
        long messagesSent,
        long candidatesContacted
) {
}
