package org.edda.userservice.dto;

import jakarta.validation.constraints.NotBlank;

public record SavedArticleRequest(@NotBlank String articleId) {

}
