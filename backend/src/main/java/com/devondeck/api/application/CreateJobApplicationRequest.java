package com.devondeck.api.application;

import jakarta.validation.constraints.NotNull;

public record CreateJobApplicationRequest(@NotNull Long jobOfferId) {
}
