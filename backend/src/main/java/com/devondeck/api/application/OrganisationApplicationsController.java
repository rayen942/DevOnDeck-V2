package com.devondeck.api.application;

import com.devondeck.api.security.JwtPrincipal;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/organisation/applications")
public class OrganisationApplicationsController {
    private final JobApplicationService applicationService;

    public OrganisationApplicationsController(JobApplicationService applicationService) {
        this.applicationService = applicationService;
    }

    @GetMapping
    public List<OrganisationApplicationResponse> list(
            @AuthenticationPrincipal JwtPrincipal principal
    ) {
        return applicationService.listForOrganisation(principal.id());
    }

    @GetMapping("/pending-count")
    public long pendingCount(@AuthenticationPrincipal JwtPrincipal principal) {
        return applicationService.countPendingForOrganisation(principal.id());
    }

    @PutMapping("/{id}/status")
    public ApplicationResponse updateStatus(
            @AuthenticationPrincipal JwtPrincipal principal,
            @PathVariable Long id,
            @Valid @RequestBody UpdateApplicationStatusRequest request
    ) {
        return applicationService.updateStatus(principal.id(), id, request.status());
    }
}
