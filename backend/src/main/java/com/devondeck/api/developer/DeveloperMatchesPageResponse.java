package com.devondeck.api.developer;

import java.util.List;

public record DeveloperMatchesPageResponse(
        List<DeveloperMatchResponse> content,
        int page,
        int size,
        long totalElements,
        int totalPages,
        boolean first,
        boolean last
) {
    public static DeveloperMatchesPageResponse of(
            List<DeveloperMatchResponse> content,
            int page,
            int size,
            long totalElements
    ) {
        int totalPages = totalElements == 0 ? 0 : (int) Math.ceil((double) totalElements / size);
        boolean first = page == 0;
        boolean last = totalPages == 0 || page >= totalPages - 1;
        return new DeveloperMatchesPageResponse(
                content,
                page,
                size,
                totalElements,
                totalPages,
                first,
                last
        );
    }
}
