package com.devondeck.api.message;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.LocalDateTime;

@Entity
@Table(name = "message")
public class Message {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "sender_organisation_id", nullable = false)
    private Long senderOrganisationId;

    @Column(name = "recipient_developer_id", nullable = false)
    private Long recipientDeveloperId;

    @Column(nullable = false, length = 5000)
    private String content;

    @Column(name = "sent_at", nullable = false, updatable = false)
    private LocalDateTime sentAt;

    @Column(name = "is_read", nullable = false)
    private boolean read;

    protected Message() {
    }

    public Message(Long senderOrganisationId, Long recipientDeveloperId, String content) {
        this.senderOrganisationId = senderOrganisationId;
        this.recipientDeveloperId = recipientDeveloperId;
        this.content = content;
        this.read = false;
    }

    @PrePersist
    void setSentAtIfMissing() {
        if (sentAt == null) {
            sentAt = LocalDateTime.now();
        }
    }

    public Long getId() {
        return id;
    }

    public Long getSenderOrganisationId() {
        return senderOrganisationId;
    }

    public Long getRecipientDeveloperId() {
        return recipientDeveloperId;
    }

    public String getContent() {
        return content;
    }

    public LocalDateTime getSentAt() {
        return sentAt;
    }

    public boolean isRead() {
        return read;
    }

    public void markAsRead() {
        read = true;
    }
}
