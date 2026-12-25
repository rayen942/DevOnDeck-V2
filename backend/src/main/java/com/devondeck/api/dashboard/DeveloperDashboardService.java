package com.devondeck.api.dashboard;

import com.devondeck.api.developer.Developer;
import com.devondeck.api.developer.DeveloperProfile;
import com.devondeck.api.developer.DeveloperProfileCvRepository;
import com.devondeck.api.developer.DeveloperProfileRepository;
import com.devondeck.api.developer.DeveloperRepository;
import com.devondeck.api.developer.repository.LanguageRepository;
import com.devondeck.api.developer.repository.SkillRepository;
import com.devondeck.api.message.MessageRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class DeveloperDashboardService {
    private static final int COMPLETION_CRITERIA_COUNT = 10;

    private final DeveloperRepository developers;
    private final DeveloperProfileRepository profiles;
    private final LanguageRepository languages;
    private final SkillRepository skills;
    private final DeveloperProfileCvRepository cvs;
    private final MessageRepository messages;

    public DeveloperDashboardService(
            DeveloperRepository developers,
            DeveloperProfileRepository profiles,
            LanguageRepository languages,
            SkillRepository skills,
            DeveloperProfileCvRepository cvs,
            MessageRepository messages
    ) {
        this.developers = developers;
        this.profiles = profiles;
        this.languages = languages;
        this.skills = skills;
        this.cvs = cvs;
        this.messages = messages;
    }

    @Transactional(readOnly = true)
    public DeveloperDashboardResponse getDashboardStats(Long developerId) {
        Developer developer = developers.findById(developerId)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Compte développeur introuvable."
                ));
        DeveloperProfile profile = profiles.findByUserId(developerId).orElse(null);
        int completion = profile == null ? 0 : calculateCompletion(developer, profile);

        return new DeveloperDashboardResponse(
                developer.getPrenom(),
                developer.getNom(),
                developer.getEmail(),
                profile == null ? null : profile.getTitle(),
                profile == null ? null : profile.getCity(),
                completion,
                messages.countByRecipientDeveloperIdAndReadFalse(developerId)
        );
    }

    private int calculateCompletion(Developer developer, DeveloperProfile profile) {
        int score = 0;
        if (hasText(developer.getPrenom()) && hasText(developer.getNom())) score++;
        if (hasText(profile.getTitle())) score++;
        if (hasText(profile.getCity())) score++;
        if (languages.countByProfileId(profile.getId()) > 0) score++;
        if (skills.countByProfileId(profile.getId()) > 0) score++;
        if (hasText(profile.getBio())) score++;
        if (hasText(profile.getGithubUrl())) score++;
        if (hasText(profile.getLinkedinUrl())) score++;
        if (profile.getExperienceYears() != null) score++;
        if (cvs.existsByProfileId(profile.getId())) score++;
        return Math.round((score * 100.0f) / COMPLETION_CRITERIA_COUNT);
    }

    private static boolean hasText(String value) {
        return value != null && !value.isBlank();
    }
}
