package com.devondeck.api.joboffer;

import java.util.List;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** Expose les offres publiées aux développeurs authentifiés. */
@RestController
@RequestMapping("/api/developer/offers")
public class DeveloperJobOfferController {
    private final JobOfferService offerService;

    /** Injecte le service métier partagé avec la gestion organisation. */
    public DeveloperJobOfferController(JobOfferService offerService) {
        this.offerService = offerService;
    }

    /** Renvoie les offres avec le nom de l'organisation émettrice. */
    @GetMapping
    public List<DeveloperJobOfferResponse> list() {
        return offerService.listForDevelopers();
    }
}
