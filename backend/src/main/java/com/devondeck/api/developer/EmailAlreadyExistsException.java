package com.devondeck.api.developer;

public class EmailAlreadyExistsException extends RuntimeException {
    public EmailAlreadyExistsException() {
        super("Un compte existe déjà avec cet e-mail.");
    }
}
