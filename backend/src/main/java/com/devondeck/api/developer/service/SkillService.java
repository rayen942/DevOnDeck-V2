package com.devondeck.api.developer.service;

import com.devondeck.api.developer.DeveloperProfile;
import com.devondeck.api.developer.DeveloperProfileService;
import com.devondeck.api.developer.InvalidProfileDataException;
import com.devondeck.api.developer.ProfileNotFoundException;
import com.devondeck.api.developer.dto.AddSkillRequest;
import com.devondeck.api.developer.dto.SkillResponse;
import com.devondeck.api.developer.entity.Skill;
import com.devondeck.api.developer.repository.SkillRepository;
import java.util.List;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

// [US-09 | T2] Gère l'ajout et la suppression des compétences du profil
@Service
public class SkillService {

    private final SkillRepository skillRepository;
    private final DeveloperProfileService profileService;

    public SkillService(
            SkillRepository skillRepository,
            DeveloperProfileService profileService
    ) {
        this.skillRepository = skillRepository;
        this.profileService = profileService;
    }

    @Transactional(readOnly = true)
    public List<SkillResponse> getSkills(Long profileId) {
        profileService.findEntityById(profileId);
        return skillRepository.findByProfileId(profileId)
                .stream()
                .map(SkillResponse::fromEntity)
                .toList();
    }

    @Transactional
    public SkillResponse addSkill(Long profileId, AddSkillRequest request, Long developerId) {
        DeveloperProfile profile = profileService.findOwnedEntityById(profileId, developerId);

        String cleanedName = request.name().trim().replaceAll("\\s+", " ");

        if (skillRepository.existsByProfileIdAndNameIgnoreCase(profileId, cleanedName)) {
            throw new InvalidProfileDataException(
                    "La compétence \"" + cleanedName + "\" est déjà dans votre profil."
            );
        }

        Skill skill = new Skill(profile, cleanedName, request.type());
        Skill saved = skillRepository.save(skill);
        return SkillResponse.fromEntity(saved);
    }

    @Transactional
    public void removeSkill(Long profileId, Long skillId, Long developerId) {
        profileService.findOwnedEntityById(profileId, developerId);

        Skill skill = skillRepository.findById(skillId)
                .orElseThrow(() -> new ProfileNotFoundException(
                        "Compétence introuvable pour l'identifiant : " + skillId
                ));

        // [US-09 | T2] Empêche la suppression d'une compétence d'un autre profil
        if (!skill.getProfile().getId().equals(profileId)) {
            throw new ProfileNotFoundException(
                    "Cette compétence n'appartient pas au profil indiqué."
            );
        }

        skillRepository.delete(skill);
    }
}
