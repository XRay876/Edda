package org.edda.userservice.dto;

import org.edda.userservice.model.Interest;
import org.edda.userservice.model.SavedArticle;
// import org.bson.types.ObjectId;

import java.time.LocalDateTime;
import java.util.List;
import com.fasterxml.jackson.annotation.JsonProperty;

public record UserResponse(
        @JsonProperty("id") String id,
        String email,
        String name,
        Integer age,
        List<Interest> interests,
        List<SavedArticle> savedArticles,
        LocalDateTime createdAt
) {}