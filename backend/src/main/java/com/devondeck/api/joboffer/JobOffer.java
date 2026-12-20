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

/** Entité persistée d'une offre et de ses compétences ordonnées (US 12 à 14). */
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

    /** Construit une offre destinée à être persistée avec ses champs déjà normalisés. */
    public JobOffer(Long organisationId, String title, String description, String secteur, String ville, List<String> skills) {
        this.organisationId = organisationId;
        this.title = title;
        this.description = description;
        this.secteur = secteur;
        this.ville = ville;
        this.skills = new ArrayList<>(skills);
        this.createdAt = LocalDateTime.now();
    }

    /** Remplace les détails modifiables sans changer le propriétaire ni la date de création. */
    public void updateDetails(String title, String description, String secteur, String ville, List<String> skills) {
        this.title = title;
        this.description = description;
        this.secteur = secteur;
        this.ville = ville;
        this.skills.clear();
        this.skills.addAll(skills);
    }

    /** Identifiant généré par la base. */
    public Long getId() {
        return id;
    }

    /** Identifiant de l'organisation propriétaire. */
    public Long getOrganisationId() {
        return organisationId;
    }

    /** Titre affiché de l'offre. */
    public String getTitle() {
        return title;
    }

    /** Description affichée de l'offre. */
    public String getDescription() {
        return description;
    }

    /** Secteur facultatif de l'offre. */
    public String getSecteur() {
        return secteur;
    }

    /** Ville facultative de l'offre. */
    public String getVille() {
        return ville;
    }

    /** Compétences conservées dans l'ordre de saisie. */
    public List<String> getSkills() {
        return skills;
    }

    /** Date de création, conservée lors d'une modification. */
    public LocalDateTime getCreatedAt() {
        return createdAt;
    }
}
