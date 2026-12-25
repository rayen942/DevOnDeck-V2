package com.devondeck.api.dashboard;

import com.devondeck.api.security.JwtPrincipal;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/organization/dashboard")
public class OrganizationDashboardController {
    private final OrganizationDashboardService dashboardService;

    public OrganizationDashboardController(OrganizationDashboardService dashboardService) {
        this.dashboardService = dashboardService;
    }

    @GetMapping
    public OrganizationDashboardResponse getDashboard(
            @AuthenticationPrincipal JwtPrincipal principal
    ) {
        return dashboardService.getDashboardStats(principal.id());
    }
}
