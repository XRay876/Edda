package org.edda.articleservice.dto;

import java.time.LocalDateTime;

public record SavedArticleResponse(
        String id,
        String articleId,
        String title,
        String imageUrl,
        LocalDateTime savedAt
) {}