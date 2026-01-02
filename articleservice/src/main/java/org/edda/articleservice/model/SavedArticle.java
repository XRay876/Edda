package org.edda.articleservice.model;

import com.fasterxml.jackson.databind.annotation.JsonSerialize;
import com.fasterxml.jackson.databind.ser.std.ToStringSerializer;
import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.bson.types.ObjectId;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.Document;
import org.springframework.data.mongodb.core.mapping.Field;

import java.time.LocalDateTime;

@Document("saved_articles")
@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class SavedArticle {

    @Id
    @JsonSerialize(using = ToStringSerializer.class)
    private ObjectId id;

    /** Владелец – id пользователя из auth-service */
    @Field("user_id")
    private ObjectId userId;

    /** Id статьи во внешнем мире (feed / parser) */
    @NotBlank
    private String articleId;

    @NotBlank
    private String title;

    @NotBlank
    private String imageUrl;

    private LocalDateTime savedAt;
}
