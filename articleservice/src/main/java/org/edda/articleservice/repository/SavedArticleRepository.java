package org.edda.articleservice.repository;

import org.bson.types.ObjectId;
import org.edda.articleservice.model.SavedArticle;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.mongodb.repository.MongoRepository;

public interface SavedArticleRepository
        extends MongoRepository<SavedArticle, ObjectId> {

    Page<SavedArticle> findByUserId(ObjectId userId, Pageable pageable);
    boolean existsByUserIdAndArticleId(ObjectId userId, String articleId);
    void deleteByUserIdAndArticleId(ObjectId userId, String articleId);
}
