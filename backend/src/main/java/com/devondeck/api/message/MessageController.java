package com.devondeck.api.message;

import com.devondeck.api.security.JwtPrincipal;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/messages")
public class MessageController {
    private final MessageService messageService;

    public MessageController(MessageService messageService) {
        this.messageService = messageService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public MessageResponse sendMessage(
            @Valid @RequestBody SendMessageRequest request,
            @AuthenticationPrincipal JwtPrincipal principal
    ) {
        return messageService.sendMessage(principal.id(), request);
    }

    @GetMapping("/received")
    public List<ReceivedMessageResponse> listReceivedMessages(
            @AuthenticationPrincipal JwtPrincipal principal
    ) {
        return messageService.listReceivedMessages(principal.id());
    }

    @PutMapping("/{id}/read")
    public MessageResponse markAsRead(
            @PathVariable Long id,
            @AuthenticationPrincipal JwtPrincipal principal
    ) {
        return messageService.markAsRead(principal.id(), id);
    }
}
