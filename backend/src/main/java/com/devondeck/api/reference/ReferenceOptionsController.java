package com.devondeck.api.reference;

import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.concurrent.TimeUnit;

@RestController
@RequestMapping("/api/reference-options")
public class ReferenceOptionsController {

    private final ReferenceOptionsService referenceOptionsService;

    public ReferenceOptionsController(ReferenceOptionsService referenceOptionsService) {
        this.referenceOptionsService = referenceOptionsService;
    }

    @GetMapping
    public ResponseEntity<ReferenceOptionsResponse> getOptions() {
        return ResponseEntity.ok()
                .cacheControl(CacheControl.maxAge(1, TimeUnit.HOURS).cachePublic())
                .body(referenceOptionsService.getOptions());
    }
}
