package com.devondeck.api.notification;

import com.devondeck.api.security.JwtPrincipal;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/notifications")
public class NotificationController {
    private final NotificationService notificationService;

    public NotificationController(NotificationService notificationService) {
        this.notificationService = notificationService;
    }

    @GetMapping
    public List<NotificationResponse> listForAuthenticatedDeveloper(
            @AuthenticationPrincipal JwtPrincipal principal
    ) {
        return notificationService.listForUser(principal.id());
    }

    @PutMapping("/{id}/read")
    @ResponseStatus(HttpStatus.OK)
    public NotificationResponse markAsRead(
            @PathVariable Long id,
            @AuthenticationPrincipal JwtPrincipal principal
    ) {
        return notificationService.markAsRead(principal.id(), id);
    }
}
