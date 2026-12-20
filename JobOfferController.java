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

/**
 * US 12, 13, 14 et modification : routes HTTP de gestion des offres.
 * Le rôle ORGANISATION est exigé par {@code SecurityConfig}.
 */
@RestController
@RequestMapping("/api/organisation/offres")
public class JobOfferController {
    private final JobOfferService offerService;

    /** Injecte le service métier des offres. */
    public JobOfferController(JobOfferService offerService) {
        this.offerService = offerService;
    }

    /**
     * US 12 : valide le corps avec {@code @Valid} (400 si invalide), crée l'offre
     * pour l'organisation du JWT et répond 201 Created.
     */
    @PostMapping
    public ResponseEntity<JobOfferResponse> create(
            @AuthenticationPrincipal JwtPrincipal principal,
            @Valid @RequestBody CreateJobOfferRequest request
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(offerService.create(principal.id(), request));
    }

    /**
     * US 13 : renvoie en 200 OK les seules offres filtrées par l'organisation
     * du JWT courant.
     */
    @GetMapping
    public List<JobOfferResponse> list(@AuthenticationPrincipal JwtPrincipal principal) {
        return offerService.listForOrganisation(principal.id());
    }

    /**
     * Extension US 12/13 : modifie uniquement l'offre de l'organisation du JWT.
     * {@code @Valid} répond 400 si le corps est invalide ; succès en 200 OK.
     */
    @PutMapping("/{id}")
    public JobOfferResponse update(
            @AuthenticationPrincipal JwtPrincipal principal,
            @PathVariable Long id,
            @Valid @RequestBody CreateJobOfferRequest request
    ) {
        return offerService.update(principal.id(), id, request);
    }

    /**
     * US 14 : supprime l'offre de l'organisation du JWT et répond 204 No Content ;
     * une offre absente ou tierce produit un 404 via le gestionnaire dédié.
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(
            @AuthenticationPrincipal JwtPrincipal principal,
            @PathVariable Long id
    ) {
        offerService.delete(principal.id(), id);
        return ResponseEntity.noContent().build();
    }
}
