package com.devondeck.api.joboffer;

import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OrderColumn;
import jakarta.persistence.Table;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "job_offer")
public class JobOffer {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "organisation_id", nullable = false)
    private Long organisationId;

    @Column(nullable = false, length = 160)
    private String title;

    @Column(nullable = false, length = 5000)
    private String description;

    @Column(length = 100)
    private String secteur;

    @Column(length = 100)
    private String ville;

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "job_offer_skill", joinColumns = @JoinColumn(name = "job_offer_id"))
    @OrderColumn(name = "skill_order")
    @Column(name = "skill", nullable = false, length = 50)
    private List<String> skills = new ArrayList<>();

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    protected JobOffer() {
    }

    public JobOffer(Long organisationId, String title, String description, String secteur, String ville, List<String> skills) {
        this.organisationId = organisationId;
        this.title = title;
        this.description = description;
        this.secteur = secteur;
        this.ville = ville;
        this.skills = new ArrayList<>(skills);
        this.createdAt = LocalDateTime.now();
    }

    public void updateDetails(String title, String description, String secteur, String ville, List<String> skills) {
        this.title = title;
        this.description = description;
        this.secteur = secteur;
        this.ville = ville;
        this.skills.clear();
        this.skills.addAll(skills);
    }

    public Long getId() {
        return id;
    }

    public Long getOrganisationId() {
        return organisationId;
    }

    public String getTitle() {
        return title;
    }

    public String getDescription() {
        return description;
    }

    public String getSecteur() {
        return secteur;
    }

    public String getVille() {
        return ville;
    }

    public List<String> getSkills() {
        return skills;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }
}
