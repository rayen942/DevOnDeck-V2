package com.devondeck.api.device;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DeviceRepository extends JpaRepository<Device, Long> {
    Optional<Device> findByToken(String token);

    List<Device> findByUserIdAndRole(Long userId, String role);
}
