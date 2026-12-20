package com.devondeck.api.developer;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.util.List;
import org.junit.jupiter.api.Test;

class MatchingCalculatorTest {

    @Test
    void computesExpectedPercentagesAndRounding() {
        List<String> offer4 = List.of("React", "Node", "MongoDB", "Docker");
        assertEquals(50, MatchingCalculator.compute(offer4, List.of("React", "Node", "Python")).matchPercent());
        assertEquals(100, MatchingCalculator.compute(offer4, List.of("React", "Node", "MongoDB", "Docker", "Vue")).matchPercent());
        assertEquals(75, MatchingCalculator.compute(offer4, List.of("React", "Docker", "Node")).matchPercent());
        assertEquals(0, MatchingCalculator.compute(offer4, List.of("Java")).matchPercent());

        List<String> offer3 = List.of("Java", "Spring Boot", "PostgreSQL");
        assertEquals(33, MatchingCalculator.compute(offer3, List.of("Java")).matchPercent());
        assertEquals(67, MatchingCalculator.compute(offer3, List.of("Java", "Spring Boot")).matchPercent());
    }

    @Test
    void handlesEmptyOfferAndEmptyDeveloperSkills() {
        MatchingCalculator.MatchingResult emptyOffer = MatchingCalculator.compute(List.of(), List.of("Java", "React"));
        assertEquals(0, emptyOffer.matchPercent());
        assertEquals(List.of(), emptyOffer.matchedSkills());
        assertEquals(List.of(), emptyOffer.missingSkills());

        MatchingCalculator.MatchingResult emptyDev = MatchingCalculator.compute(List.of("Java", "React"), List.of());
        assertEquals(0, emptyDev.matchPercent());
        assertEquals(List.of(), emptyDev.matchedSkills());
        assertEquals(List.of("Java", "React"), emptyDev.missingSkills());
    }

    @Test
    void normalizesWhitespaceCaseDuplicatesAndRequiresExactMatch() {
        MatchingCalculator.MatchingResult result = MatchingCalculator.compute(
                List.of("  React ", "react", "Node  JS", "Docker"),
                List.of("REACT", "React Native", "  node   js ", "node js")
        );

        assertEquals(67, result.matchPercent());
        assertEquals(List.of("React", "Node JS"), result.matchedSkills());
        assertEquals(List.of("Docker"), result.missingSkills());
    }
}
