package com.devondeck.api.dashboard;

public record DeveloperDashboardResponse(
        int profileCompletionPercentage,
        long unreadMessages
) {
}
