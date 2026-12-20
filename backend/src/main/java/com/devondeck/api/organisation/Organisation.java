package com.devondeck.api.organisation;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "organisations")
public class Organisation {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "raison_sociale", nullable = false, length = 200)
    private String raisonSociale;

    @Column(nullable = false, length = 100)
    private String secteur;

    @Column(length = 100)
    private String ville;

    @Column(name = "site_web", length = 255)
    private String siteWeb;

    @Column(nullable = false, unique = true, length = 254)
    private String email;

    // Cette colonne stocke le hash BCrypt, jamais le mot de passe en clair.
    @Column(name = "password_hash", nullable = false, length = 100)
    private String passwordHash;

    protected Organisation() {
    }

    public Organisation(
            String raisonSociale,
            String secteur,
            String ville,
            String siteWeb,
            String email,
            String passwordHash
    ) {
        this.raisonSociale = raisonSociale;
        this.secteur = secteur;
        this.ville = ville;
        this.siteWeb = siteWeb;
        this.email = email;
        this.passwordHash = passwordHash;
    }

    public Long getId() {
        return id;
    }

    public String getRaisonSociale() {
        return raisonSociale;
    }

    public String getSecteur() {
        return secteur;
    }

    public String getVille() {
        return ville;
    }

    public String getSiteWeb() {
        return siteWeb;
    }

    public String getEmail() {
        return email;
    }

    public void setRaisonSociale(String raisonSociale) {
        this.raisonSociale = raisonSociale;
    }

    public void setSecteur(String secteur) {
        this.secteur = secteur;
    }

    public void setVille(String ville) {
        this.ville = ville;
    }

    public void setSiteWeb(String siteWeb) {
        this.siteWeb = siteWeb;
    }

    public String getPasswordHash() {
        return passwordHash;
    }
}
