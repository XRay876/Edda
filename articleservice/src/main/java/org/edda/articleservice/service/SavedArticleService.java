package org.edda.articleservice.service;

import org.bson.types.ObjectId;
import org.edda.articleservice.dto.CreateSavedArticleRequest;
import org.edda.articleservice.dto.PageResponse;
import org.edda.articleservice.dto.SavedArticleResponse;
import org.springframework.data.domain.Pageable;

public interface SavedArticleService {
    PageResponse<SavedArticleResponse> list(ObjectId userId, Pageable p);
    SavedArticleResponse save(ObjectId userId, CreateSavedArticleRequest dto);
    void remove(ObjectId userId, String articleId);
}
