package com.devondeck.api.joboffer;

import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

/** Convertit les offres absentes/en propriété tierce en réponse HTTP 404. */
@RestControllerAdvice(assignableTypes = {
        JobOfferController.class
})
public class JobOfferExceptionHandler {
    /** Renvoie le message de l'exception sans révéler si l'offre appartient à un tiers. */
    @ExceptionHandler(JobOfferNotFoundException.class)
    public ResponseEntity<Map<String, String>> handleNotFound(JobOfferNotFoundException exception) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(Map.of("message", exception.getMessage()));
    }
}
