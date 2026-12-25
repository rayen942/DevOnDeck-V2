package com.devondeck.api.joboffer;

import java.util.List;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/developer/offers")
public class DeveloperJobOfferController {
    private final JobOfferService offerService;

    public DeveloperJobOfferController(JobOfferService offerService) {
        this.offerService = offerService;
    }

    @GetMapping
    public List<DeveloperJobOfferResponse> list() {
        return offerService.listForDevelopers();
    }
}
