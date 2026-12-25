package com.devondeck.api.message;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;

public record SendMessageRequest(
        @NotNull @Positive Long recipientDeveloperId,
        @NotBlank @Size(max = 5000) String content
) {
}
