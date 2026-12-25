package com.devondeck.api.application;

import com.devondeck.api.security.JwtPrincipal;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/developer/applications")
public class DeveloperApplicationsController {
    private final JobApplicationService applicationService;

    public DeveloperApplicationsController(JobApplicationService applicationService) {
        this.applicationService = applicationService;
    }

    @GetMapping
    public List<ApplicationResponse> listForAuthenticatedDeveloper(
            @AuthenticationPrincipal JwtPrincipal principal
    ) {
        return applicationService.listForDeveloper(principal.id());
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ApplicationResponse apply(
            @AuthenticationPrincipal JwtPrincipal principal,
            @Valid @RequestBody CreateJobApplicationRequest request
    ) {
        return applicationService.apply(principal.id(), request.jobOfferId());
    }
}
