package com.devondeck.api.dashboard;

import com.devondeck.api.developer.Developer;
import com.devondeck.api.developer.DeveloperProfile;
import com.devondeck.api.developer.DeveloperProfileCvRepository;
import com.devondeck.api.developer.DeveloperProfileRepository;
import com.devondeck.api.developer.DeveloperRepository;
import com.devondeck.api.developer.ProfileLanguageRepository;
import com.devondeck.api.developer.ProfileSkillRepository;
import com.devondeck.api.message.MessageRepository;
import java.util.Optional;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class DeveloperDashboardService {
    private static final int COMPLETION_CRITERIA_COUNT = 10;

    private final DeveloperRepository developers;
    private final DeveloperProfileRepository profiles;
    private final ProfileLanguageRepository languages;
    private final ProfileSkillRepository skills;
    private final DeveloperProfileCvRepository cvs;
    private final MessageRepository messages;

    public DeveloperDashboardService(
            DeveloperRepository developers,
            DeveloperProfileRepository profiles,
            ProfileLanguageRepository languages,
            ProfileSkillRepository skills,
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
        Optional<DeveloperProfile> profile = profiles.findByUserId(developerId);
        int completion = profile
                .map(value -> calculateCompletion(
                        developers.findById(developerId).orElse(null),
                        value
                ))
                .orElse(0);

        return new DeveloperDashboardResponse(
                completion,
                messages.countByRecipientDeveloperIdAndReadFalse(developerId)
        );
    }

    private int calculateCompletion(Developer developer, DeveloperProfile profile) {
        int score = 0;
        if (hasText(developer == null ? null : developer.getPrenom())
                && hasText(developer == null ? null : developer.getNom())) score++;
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
