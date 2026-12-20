package com.devondeck.api.developer;

import java.util.List;
import org.springframework.data.domain.Page;

public record AvailableDevelopersPageResponse(
        List<AvailableDeveloperResponse> content,
        int page,
        int size,
        long totalElements,
        int totalPages,
        boolean first,
        boolean last
) {
    public static AvailableDevelopersPageResponse from(
            Page<?> pageResult,
            List<AvailableDeveloperResponse> content
    ) {
        return new AvailableDevelopersPageResponse(
                content,
                pageResult.getNumber(),
                pageResult.getSize(),
                pageResult.getTotalElements(),
                pageResult.getTotalPages(),
                pageResult.isFirst(),
                pageResult.isLast()
        );
    }
}
