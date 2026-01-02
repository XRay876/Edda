package org.edda.userservice.model;

import jakarta.validation.constraints.NotBlank;
import lombok.*;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class SavedArticle {
    @NotBlank
    private String articleId;
    private LocalDateTime savedAt;
}
