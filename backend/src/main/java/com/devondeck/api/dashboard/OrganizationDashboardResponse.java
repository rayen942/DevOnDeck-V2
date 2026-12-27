package com.devondeck.api.dashboard;

public record OrganizationDashboardResponse(
        long publishedOffers,
        long messagesSent,
        long candidatesContacted
) {
}
