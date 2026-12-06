package com.devondeck.api.developer;

import com.devondeck.api.security.JwtPrincipal;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/profiles/{id}/skills")
public class ProfileSkillController {

    private final ProfileSkillService skillService;

    public ProfileSkillController(ProfileSkillService skillService) {
        this.skillService = skillService;
    }

    @GetMapping
    public ResponseEntity<List<SkillResponse>> getSkills(@PathVariable Long id) {
        return ResponseEntity.ok(skillService.getSkills(id));
    }

    @PutMapping
    public ResponseEntity<SkillResponse> addSkill(
            @PathVariable Long id,
            @AuthenticationPrincipal JwtPrincipal principal,
            @Valid @RequestBody AddSkillRequest request
    ) {
        return ResponseEntity.ok(skillService.addSkill(id, request, principal.id()));
    }

    @DeleteMapping("/{skillId}")
    public ResponseEntity<Void> removeSkill(
            @PathVariable Long id,
            @PathVariable Long skillId,
            @AuthenticationPrincipal JwtPrincipal principal
    ) {
        skillService.removeSkill(id, skillId, principal.id());
        return ResponseEntity.noContent().build();
    }
}
