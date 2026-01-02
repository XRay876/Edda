package org.edda.articleservice.dto;

import jakarta.validation.constraints.NotBlank;

public record CreateSavedArticleRequest(
        @NotBlank String articleId,
        @NotBlank String title,
        String imageUrl
) {}