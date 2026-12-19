package com.devondeck.api.developer.controller;

import com.devondeck.api.developer.dto.AddSkillRequest;
import com.devondeck.api.developer.dto.SkillResponse;
import com.devondeck.api.developer.service.SkillService;
import com.devondeck.api.security.JwtPrincipal;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/profiles/{id}/skills")
// [US-09 | T2] API d'ajout, de consultation et de suppression des compétences
public class SkillController {

    private final SkillService skillService;

    public SkillController(SkillService skillService) {
        this.skillService = skillService;
    }

    @GetMapping
    public ResponseEntity<List<SkillResponse>> getSkills(@PathVariable Long id) {
        return ResponseEntity.ok(skillService.getSkills(id));
    }

    @org.springframework.web.bind.annotation.RequestMapping(
            method = {RequestMethod.POST, RequestMethod.PUT}
    )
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
