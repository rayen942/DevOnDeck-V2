package com.devondeck.api.developer;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDateTime;

@Entity
@Table(name = "developer_profile_cv")
public class DeveloperProfileCv {
    @Id
    @Column(name = "profile_id")
    private Long profileId;

    @Column(name = "file_name", nullable = false, length = 255)
    private String fileName;

    @Column(name = "file_data", nullable = false, columnDefinition = "bytea")
    private byte[] fileData;

    @Column(name = "uploaded_at", nullable = false, updatable = false)
    private LocalDateTime uploadedAt;

    protected DeveloperProfileCv() {
    }

    public DeveloperProfileCv(Long profileId, String fileName, byte[] fileData) {
        this.profileId = profileId;
        this.fileName = fileName;
        this.fileData = fileData;
        this.uploadedAt = LocalDateTime.now();
    }

    public Long getProfileId() {
        return profileId;
    }

    public String getFileName() {
        return fileName;
    }

    public byte[] getFileData() {
        return fileData;
    }
}
