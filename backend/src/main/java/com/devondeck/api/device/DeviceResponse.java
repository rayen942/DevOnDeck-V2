package com.devondeck.api.device;

import java.time.LocalDateTime;

public record DeviceResponse(
        Long id,
        String token,
        LocalDateTime createdAt
) {
    public static DeviceResponse from(Device device) {
        return new DeviceResponse(
                device.getId(),
                device.getToken(),
                device.getCreatedAt()
        );
    }
}
