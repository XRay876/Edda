package org.edda.userservice.dto;

import jakarta.validation.constraints.*;
public record UpdateUserRequest(
        @NotBlank String name,
        @Min(1) @Max(120) Integer age
) {}