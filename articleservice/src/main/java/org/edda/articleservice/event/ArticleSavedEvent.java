package org.edda.articleservice.event;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class ArticleSavedEvent {
    private String userId;
    private String articleId;
    private LocalDateTime savedAt;
}
