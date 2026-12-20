package com.devondeck.api.developer.entity;

import com.devondeck.api.developer.DeveloperProfile;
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
@Entity
@Table(name = "profile_skill")
// [US-09 | T1] Entité Skill : stocke un framework, une librairie ou une compétence
public class Skill {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "profile_id", nullable = false)
    private DeveloperProfile profile;

    @Column(nullable = false, length = 100)
    private String name;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private SkillType type;

    public Skill(DeveloperProfile profile, String name, SkillType type) {
        this.profile = profile;
        this.name = name;
        this.type = type;
    }

    protected Skill() {
    }

    public Skill(Long id, DeveloperProfile profile, String name, SkillType type) {
        this.id = id;
        this.profile = profile;
        this.name = name;
        this.type = type;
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

    public SkillType getType() {
        return type;
    }

    public void setType(SkillType type) {
        this.type = type;
    }
}
