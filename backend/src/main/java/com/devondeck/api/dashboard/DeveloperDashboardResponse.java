package com.devondeck.api.dashboard;

public record DeveloperDashboardResponse(
        String firstName,
        String lastName,
        String email,
        String title,
        String city,
        int profileCompletionPercentage,
        long unreadMessages
) {
}
