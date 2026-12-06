package com.devondeck.api.joboffer;

import com.devondeck.api.security.JwtPrincipal;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** Réservé au rôle ORGANISATION (SecurityConfig : /api/organisation/**). */
@RestController
@RequestMapping("/api/organisation/offres")
public class JobOfferController {
    private final JobOfferService offerService;

    public JobOfferController(JobOfferService offerService) {
        this.offerService = offerService;
    }

    @PostMapping
    public ResponseEntity<JobOfferResponse> create(
            @AuthenticationPrincipal JwtPrincipal principal,
            @Valid @RequestBody CreateJobOfferRequest request
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(offerService.create(principal.id(), request));
    }

    @GetMapping
    public List<JobOfferResponse> list(@AuthenticationPrincipal JwtPrincipal principal) {
        return offerService.listForOrganisation(principal.id());
    }

    @PutMapping("/{id}")
    public JobOfferResponse update(
            @AuthenticationPrincipal JwtPrincipal principal,
            @PathVariable Long id,
            @Valid @RequestBody CreateJobOfferRequest request
    ) {
        return offerService.update(principal.id(), id, request);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(
            @AuthenticationPrincipal JwtPrincipal principal,
            @PathVariable Long id
    ) {
        offerService.delete(principal.id(), id);
        return ResponseEntity.noContent().build();
    }
}
