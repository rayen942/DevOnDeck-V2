package com.devondeck.api.joboffer;

import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice(assignableTypes = {
        JobOfferController.class
})
public class JobOfferExceptionHandler {
    @ExceptionHandler(JobOfferNotFoundException.class)
    public ResponseEntity<Map<String, String>> handleNotFound(JobOfferNotFoundException exception) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(Map.of("message", exception.getMessage()));
    }
}
