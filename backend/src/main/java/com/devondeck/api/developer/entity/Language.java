package com.devondeck.api.developer.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import com.devondeck.api.developer.DeveloperProfile;

// [US-08 | T1] Entité Language : stocke un langage et son niveau
@Entity
@Table(name = "profile_language")
public class Language {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "profile_id", nullable = false)
    private DeveloperProfile profile;

    @Column(name = "language", nullable = false, length = 100)
    private String name;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private LanguageLevel level;

    public Language(DeveloperProfile profile, String name, LanguageLevel level) {
        this.profile = profile;
        this.name = name;
        this.level = level;
    }

    protected Language() {
    }

    public Language(Long id, DeveloperProfile profile, String name, LanguageLevel level) {
        this.id = id;
        this.profile = profile;
        this.name = name;
        this.level = level;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public DeveloperProfile getProfile() {
        return profile;
    }

    public void setProfile(DeveloperProfile profile) {
        this.profile = profile;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public LanguageLevel getLevel() {
        return level;
    }

    public void setLevel(LanguageLevel level) {
        this.level = level;
    }
}
