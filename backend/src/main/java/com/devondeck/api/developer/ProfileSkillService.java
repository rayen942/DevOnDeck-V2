package com.devondeck.api.developer;

import java.util.List;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ProfileSkillService {

    private final ProfileSkillRepository skillRepository;
    private final DeveloperProfileService profileService;

    public ProfileSkillService(
            ProfileSkillRepository skillRepository,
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
                .collect(Collectors.toList());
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

        ProfileSkill skill = new ProfileSkill(profile, cleanedName, request.type());
        ProfileSkill saved = skillRepository.save(skill);
        return SkillResponse.fromEntity(saved);
    }

    @Transactional
    public void removeSkill(Long profileId, Long skillId, Long developerId) {
        profileService.findOwnedEntityById(profileId, developerId);

        ProfileSkill skill = skillRepository.findById(skillId)
                .orElseThrow(() -> new ProfileNotFoundException(
                        "Compétence introuvable pour l'identifiant : " + skillId
                ));

        // Vérifier que la compétence appartient bien à ce profil
        if (!skill.getProfile().getId().equals(profileId)) {
            throw new ProfileNotFoundException(
                    "Cette compétence n'appartient pas au profil indiqué."
            );
        }

        skillRepository.delete(skill);
    }
}
