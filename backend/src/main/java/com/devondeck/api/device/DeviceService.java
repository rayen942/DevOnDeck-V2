package com.devondeck.api.device;

import java.util.List;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class DeviceService {
    private final DeviceRepository devices;

    public DeviceService(DeviceRepository devices) {
        this.devices = devices;
    }

    @Transactional
    public DeviceResponse registerDevice(Long userId, String role, String rawToken) {
        String token = rawToken.trim();
        Device device = devices.findByToken(token)
                .map(existing -> {
                    existing.assignTo(userId, role);
                    return existing;
                })
                .orElseGet(() -> devices.save(new Device(userId, role, token)));
        return DeviceResponse.from(device);
    }

    @Transactional(readOnly = true)
    public List<String> listTokensForUser(Long userId, String role) {
        return devices.findByUserIdAndRole(userId, role).stream()
                .map(device -> device.getToken())
                .toList();
    }
}
