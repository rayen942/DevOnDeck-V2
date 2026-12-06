package com.devondeck.api.developer;

import com.devondeck.api.security.JwtPrincipal;
import jakarta.servlet.http.HttpServletRequest;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/profiles/{id}/cv")
public class ProfileCvController {
    private final ProfileCvService profileCvService;

    public ProfileCvController(ProfileCvService profileCvService) {
        this.profileCvService = profileCvService;
    }

    @PutMapping(consumes = MediaType.APPLICATION_PDF_VALUE)
    public ResponseEntity<ProfileCvUploadResponse> upload(
            @PathVariable Long id,
            @RequestParam String fileName,
            @AuthenticationPrincipal JwtPrincipal principal,
            HttpServletRequest request
    ) throws IOException {
        return ResponseEntity.ok(
                profileCvService.upload(id, principal.id(), fileName, request.getInputStream())
        );
    }

    @GetMapping(produces = MediaType.APPLICATION_PDF_VALUE)
    public ResponseEntity<byte[]> download(
            @PathVariable Long id,
            @AuthenticationPrincipal JwtPrincipal principal
    ) {
        DeveloperProfileCv cv = profileCvService.download(id, principal);
        return ResponseEntity.ok()
                .contentType(MediaType.APPLICATION_PDF)
                .header(HttpHeaders.CACHE_CONTROL, "no-store")
                .header(
                        HttpHeaders.CONTENT_DISPOSITION,
                        ContentDisposition.attachment()
                                .filename(cv.getFileName(), StandardCharsets.UTF_8)
                                .build()
                                .toString()
                )
                .body(cv.getFileData());
    }

    @DeleteMapping
    public ResponseEntity<Void> delete(
            @PathVariable Long id,
            @AuthenticationPrincipal JwtPrincipal principal
    ) {
        profileCvService.delete(id, principal.id());
        return ResponseEntity.noContent().build();
    }
}
