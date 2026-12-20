package com.devondeck.api.joboffer;

/** Signale qu'une offre est absente ou n'appartient pas à l'organisation appelante. */
public class JobOfferNotFoundException extends RuntimeException {
    /** Conserve le message métier exposé par le gestionnaire HTTP. */
    public JobOfferNotFoundException(String message) {
        super(message);
    }
}
