package com.devondeck.api.device;

import com.devondeck.api.security.JwtPrincipal;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** Protégé par JWT (SecurityConfig : anyRequest().authenticated()). L'utilisateur vient toujours du token. */
@RestController
@RequestMapping("/api/devices")
public class DeviceController {
    private final DeviceService deviceService;

    public DeviceController(DeviceService deviceService) {
        this.deviceService = deviceService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.OK)
    public DeviceResponse register(
            @Valid @RequestBody RegisterDeviceRequest request,
            @AuthenticationPrincipal JwtPrincipal principal
    ) {
        return deviceService.registerDevice(principal.id(), principal.role(), request.token());
    }
}
