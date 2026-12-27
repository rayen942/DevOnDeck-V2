package com.devondeck.api.device;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record RegisterDeviceRequest(
        @NotBlank(message = "Le jeton de l'appareil est obligatoire.")
        @Size(max = 512, message = "Le jeton de l'appareil est trop long.")
        String token
) {
}
