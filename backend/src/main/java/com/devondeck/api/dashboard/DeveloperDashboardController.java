package com.devondeck.api.dashboard;

import com.devondeck.api.security.JwtPrincipal;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/developer/dashboard")
public class DeveloperDashboardController {
    private final DeveloperDashboardService dashboardService;

    public DeveloperDashboardController(DeveloperDashboardService dashboardService) {
        this.dashboardService = dashboardService;
    }

    @GetMapping
    public DeveloperDashboardResponse getDashboard(
            @AuthenticationPrincipal JwtPrincipal principal
    ) {
        return dashboardService.getDashboardStats(principal.id());
    }
}
